# Version history

The version is shown as 1.0 (433) in Settings › About, at the foot of the Mac sidebar and at the foot of Browse on the iPhone. Newest first.

## Build 433 · 1 January 2027

**A search field in every long list.** Before, some long lists could only be scrolled. Now you type a few letters and the name is there.

### New: Search… on top of a long menu
With more than 6 names, **Search…** is the first row. It opens a small page with the field ready to type in.
- **Move to** in a task's menu: all your projects and areas, and the Inbox.
- **File N lines** in the Inbox, when you have ticked several lines.
- **In area** on a project, **Part of** on an area, **Serves** on a project, an area or a goal, and **Give it an aspiration**: in the menus of the lists and on the buttons of the page.
- **Snippet** on a note.

### New: a field in the list itself
- **Where things go** (the right column of the Inbox on the Mac and the iPad): a field above the projects and areas. Return files the picked line to the first one shown.
- **Save to** in Quick Capture on the Mac: a list with a search field, no longer one long menu.
- **Tags on a note, a new note or a capture:** what you type now narrows your tags. Before, the field only made a new tag. **Add** under the field still makes one. On the iPhone the list is now a page from below.
- **The New screen:** the field in **Serves**, **In area**, **Part of** and **Template** narrows the list. Return makes the new one as before, or takes the one with exactly that name. **Add goal**, **Add aspiration** and **Add area** work as before.
- **Who is it about?** and **People in this note:** what you type narrows the people you already use. Before, only the first 12 could be seen.
- **Tags in the filters of Search and All actions:** with more than 10 tags, **Choose tags…** opens a list with a search field, and the ticked tags stand beside it. Before, every tag was a box.
- **Calendars** (time blocks and Settings): with more than 10 calendars, the list has a search field.

### Fixed
- **Move a task:** when it cannot be moved because the place or the note is gone, PARAGON says so. Before, nothing happened and nothing was said.

### Not changed
- Short menus look as before, and every list has the same choices in the same order.

## Build 432 · 1 January 2027

**Two more boxes you can see.**

### Fixed
- **Quick Capture on the iPhone:** the box you type in has a clear edge. Before, it was only a pale grey area.
- **Search projects and areas** (when you file something): a clear edge. Before, a line that hardly showed.

## Build 431 · 1 January 2027

**The text boxes that build 430 missed.**

### Fixed
- **Voice words** (the list of names you say): the two lines for each word had no box. Now both have one.
- **Share to PARAGON** on the iPhone and iPad: the words and "Find a project" had no box. Now they have.
- **Jump page on the iPhone:** a box stood inside a second box. Now there is one.
- **Date window on the iPhone:** the fine line round the field hardly showed. It now has the same box as everywhere.
- **Ask your notes** and the **title of a recording:** a clear edge round the field.
- **A time block's Notes** showed the code word ams-para:timeblock. It is hidden now; the calendar entry keeps it, so PARAGON still knows its own blocks.
- A tap on the edge of a box starts typing too.

## Build 430 · 31 December 2026

**Every box you type in can be seen.** Before, some fields had no frame at all, and Apple's frame almost disappeared at night. Now they all have the same box: a light field with a clear edge, by day and by night, on iPhone, iPad and Mac.

### Changed
- **Time block** (Today's schedule): before, Title and Notes on the Mac were rows with no box. Now the name stands at the left and a box beside it, with an example of what to write: "Write the report", "Anything to remember".
- **Settings, Search settings:** before, only a magnifying glass on the Mac. Now a box with the words "Search settings" in it.
- **Find a project** (adding something to a project) and **Jump to a screen or a note:** now in a box.
- **All other fields** that had Apple's thin frame (names, numbers, dates, links, tags, search fields, the share sheet on the Mac) have the new, clearer box.
- **Make project on the Mac:** the answer boxes look the same as the name box.

### Not changed
- Note pages, the capture and search fields that already had their own box, and the small question windows.

## Build 429 · 31 December 2026

**A Pomodoro from a task.** You start it in PARAGON, PomoTimer runs it, and the time comes back to the project.

### New: Start a Pomodoro
- **"Start a Pomodoro" stands under "Start the clock"**, with a tomato: in a task's menu (hold the task, or right-click on the Mac), under the times of "How long?", and in One thing.
- It opens PomoTimer with the task and its project, with the template you used last.
- **Is PARAGON's own clock on?** Then a question comes first: "Stop it, start the Pomodoro" or "Keep the clock". The clock's time is written under Worked before the Pomodoro starts.
- The line shows only when PomoTimer 0.3 or newer is on the same device and was opened once.

### New: the time comes back
- **When you keep the session in PomoTimer, its focus time is written under Worked** in that day's note, with the project's name. It counts in Time spent and in Where my time went, like the clock's time. Before, only PARAGON's own clock counted.
- It happens when you come back to PARAGON on the same device. A message says how much: "25 min on “Book the night train” from PomoTimer, written under Worked."
- **Not counted twice.** If the clock already wrote time for the same project in those minutes, only the missing ones are added.
- If the time cannot be written at once, for example because a newer note is still coming from iCloud, PARAGON tries again by itself.

### Changed
- The question "Switch the clock" now says when the running clock's time is not written: under half a minute, or over 12 hours. Before, it always promised the time.

### Good to know
- Breaks and pauses are not counted. The line under Worked ends when you stopped the session, and is as long as your focus time. After a long pause the line can therefore stand later than the real hours, or in the next day's note. If the clock ran on the same project in those later hours, some or all of the Pomodoro's minutes can be missing, or some counted twice. A message says so when none were added.
- If PARAGON's clock runs in the same minutes, the Pomodoro's time waits until you stop the clock. A message says so.
- A session of less than one minute gives no line.
- If you change or remove a session in PomoTimer later, the line under Worked stays. Change it in the day's note.
- Tasks in Work notes have no Pomodoro, as they have no clock.

## Build 428 · 31 December 2026

**Milestones.** A project page shows the days when something must be ready, and whether they fit before the deadline.

### New: Milestones on the project page
- **A thin line** runs from the day the project was made to its deadline, with a diamond for each milestone, a pennant at the deadline and the word "today" where you are.
- **A row for each milestone** says its name, its day and the days left: "in 9 days", "today" or "3 days over".
- **Add milestone** asks for a name and a day. Press the words of a milestone to change or remove it. Removing has an Undo.
- **Press the diamond** when a milestone is reached. It is filled then, and the row says on which day.
- **"1 milestone is after the deadline"** in orange: the plan does not fit yet.
- With more than 8 milestones, 8 are shown: the last ones reached and the next ones. "Show all" shows the rest.
- A milestone rings like a task: at 09:00 on its day through Apple Reminders, with Reminders sync on.

### Changed
- Milestones are no longer in the project's Tasks list. They have their own panel. One with steps under it stands in both.
- In other lists, such as Today, a milestone has a diamond and the word "Milestone". Before, the row showed "#milestone". The calendar, the Map and the widgets leave the tag out.
- Renaming a milestone in a list or in Apple Reminders keeps it a milestone.
- The tag #milestone cannot be renamed or removed on the Tags page: that would turn every milestone into a task.

### Good to know
- Milestones are not counted in "5 of 8" and are never the next task, as before.
- A device with build 427 or older shows a milestone as a task with a day.

## Build 427 · 31 December 2026

**A folder for each project.** Files and scans of a project lie together in one place, the same on the iPhone, the iPad and the Mac.

### New: a project has its own folder
- **Material on the project page has "Open folder".** It opens the project's folder in Finder on the Mac and in the Files app on the iPhone and iPad. PARAGON makes the folder the first time you need it.
- The folders lie in your notes folder, under **Project Files**, each with its project's name.
- **What lies in the folder is listed under Material**, the newest first. That goes for files you put in with Finder or Files too. With more than 8 files, "Show all" shows the rest, up to 200; Open folder has them all.
- **The folder never moves.** You can rename, archive or remove the project, and take it back: it finds its files. The folder keeps its first name.
- An archived project still shows its Material when there is something in it. Before, Material was gone after archiving.

### New: any kind of file
- **Add file takes every kind of file**: Word, Excel, films, drawings. Before, only pictures and PDFs. The original stays where it is.
- A press opens a file: on the Mac in its own app, on the iPhone and iPad as a preview.
- A file that is still in iCloud says "in iCloud". A press fetches it. The iPhone does not fetch large files by itself.

### New: scan into a project (iPhone and iPad)
- **Scan** in Material opens the camera. All pages become one PDF in the project's folder, named with the day and the time.

### Changed
- Pictures and PDFs you add or share to a project now go into the project's folder. Before, they went into the shared folders Pictures and Attachments. What is there already stays there and still opens.
- **Remove file…** (hold a file, or right-click it) asks first. The file goes to the Trash, on the iPhone to Recently Deleted in Files.

### Good to know
- PARAGON's second backup outside your notes folder holds pictures, PDFs and text files of a project. Other kinds are not in it. Material says so when a project has such files.
- A device with build 426 or older does not list these files. It fetches all of them from iCloud, large ones too.
- Removing a project leaves its folder and its files where they are.

## Build 426 · 30 December 2026

**The second reliability build.** Fewer double notes, widget ticks that no longer wait for you, and fresh steps for repeating tasks. No screen has moved.

### New: two versions of a note become one
- **When two of your devices change the same note before iCloud has caught up, PARAGON now puts both changes into the one note.** This helps the Inbox most. Before, you got a second note with "(conflict …)" in its name and had to compare the two yourself.
- PARAGON does it only when it is certain what each device changed. For that, each device keeps a small list of its own saves. The list holds no words from your notes.
- In doubt it keeps the second note, as before: for example when both devices changed the same line, when one removed a line that the other one changed, or when it is not certain which version came first.
- A short message says it: "“Inbox” was changed on two devices. Both changes are in it."
- It works when both devices have build 426 or newer. With an older build on the other device you get the second note as before, up to ten minutes later.

### New: a tick on the widget no longer waits for you (iPhone and iPad)
- **PARAGON writes a task you tick on a widget into its note while PARAGON is closed**, and brings it to Apple Reminders. Before, both waited until you opened PARAGON, so a finished task could still ring.
- The iPhone decides when it gives PARAGON these few seconds. It can be minutes, it can be hours. Opening PARAGON is still the fastest way.
- After you swipe PARAGON away in the app switcher, the iPhone does not start it by itself until you open it again.
- **Settings › Widget** says whether the iPhone allows it, and when PARAGON last looked. It needs Background App Refresh.
- A tick that could not be written is told to you the next time you open PARAGON.

### New: fresh steps for a repeating task
- **Tick a repeating task, and the next one has all its steps open again.** Before, the steps moved to the next one as they were, the ticked ones still ticked.
- **The finished task keeps its own steps.** Before, it stood there without them.
- Steps you had not done are crossed out under the finished task, so nothing stands open twice and nothing rings twice.
- A step with a day of its own moves as many days as the task.
- Take the tick off again, and the note is as it was, as long as you have not changed the next one.
- It is the same in the lists, in the text of a note, on a widget and in Apple Reminders.

### Fixed
- **A tick you take off in PARAGON stays off.** Before, your other device could bring it back when it synced first.
- **Taking the tick off a repeating task in Apple Reminders gives the note back as it was.** Before, the line for next time stayed as a second open task.

### Under the hood
- The automatic screen test on the Mac that was red after build 425 is repaired. The fault was in the test, not in PARAGON.

## Build 425 · 30 December 2026

**A reliability build.** The whole app was checked for weak spots: things that depend on iCloud, on Apple Reminders, on the right moment, or on PARAGON not being closed in the middle. What was found is repaired here. Nothing works differently in daily use, and no screen has moved.

### Fixed: alarms and Apple Reminders
- **A date, time or deadline you change reaches Apple Reminders within seconds**, on the iPhone also when you leave PARAGON right after the change. Before: at the next timed sync, up to a whole interval later, so an alarm could come late or not at all.
- PARAGON syncs with Reminders half a minute after it opens. Before: only after the first timed interval.
- **A task you change while a sync is running keeps your words.** Before, the sync could write the older words back.
- **Archiving a project stops PARAGON's alarms for its open tasks.** Before, they went on ringing. Alarms you set yourself in Reminders stay. Take the project out of the archive and the alarms are back. A project you share is left alone, because the other person may still need its alarms.
- **A tick you make in Apple Reminders stays**, also when the task's day or words were changed in PARAGON before the next sync, or when your other device syncs first. Before, the tick was taken off again.
- A deadline you took away stops ringing also when the device that set its alarm is gone.
- Renaming the list "PARAGON Deadlines" in Reminders no longer doubles the deadline alarms, also on a new phone.
- A deadline alarm you put off to a later day in Reminders is left alone.
- A repeating task ticked on two devices no longer makes two different next lines, and its next reminder comes one sync sooner.
- A sync that the iPhone put to sleep half-way starts afresh. Before, it carried on with what it had read earlier.
- A sync problem is shown once, not at every timed sync. A sync that takes longer than five minutes says so.

### Fixed: Put back and Undo
- **Tasks that come back get their reminders again**, and another device no longer marks them as cancelled.
- Undo right after removing a task always finds its reminder still there.
- The question "Remove its reminders too?" goes away when you have already put the project back.

### Fixed: the Inbox and other notes in iCloud
- **A line sent to PARAGON waits a moment while iCloud is still bringing a newer Inbox**: a share, a line from another app, an idea ticked in Seedboard, the line of a voice note. Before, it was written into the old Inbox, and that could leave a second one named "(conflict …)". It waits two minutes at most. PARAGON also gives iCloud a few seconds after a start, and when the Mac wakes.
- A rename that was cut off because PARAGON was closed is finished at the next start, so no note keeps a link to the old name.
- A share with pictures or PDFs is filed once, also when PARAGON is closed in the middle.
- Sharing several links at once makes a line for each. One that could not be read is named.
- A copy of a project's file no longer takes over the links of the original.
- Things handed over by other apps find their project also after it was renamed, and wait while it is still in iCloud. A task from Finance Steward whose project is not on this device goes to your Inbox after a day, and PARAGON says so. Before, it was lost.

### Fixed: backups
- A backup that is incomplete says how many notes are missing, and a restore says which could not be put back. Before, it looked whole.
- A backup that was cut off, because the storage was full, is made again. Before, it waited until a note changed. The copy made before a restore is always a complete new one in that case.
- The daily backup is made on every new day, also on a Mac that stays open overnight.

### Fixed: writing
- **⌘N, quick capture and the capture button no longer take the place of a page you are typing in.** The new page opens when you close it.
- A swipe down no longer throws away words in Close the day, a plan block, a time block, a snippet or a new template.
- Words under Capture stay when you save a note first.
- Pasted words with a line break stay one task, with their date.
- The cursor stays at your words when the note changes under you.
- Removing a note right after typing keeps the last words in the removed note.
- **A sketch that is still on its way from iCloud says so.** Before, it opened as an empty page that could be saved over it.
- Show words and Make tasks write under the right picture, also when you type meanwhile.
- Person: when nobody is chosen yet, a typed name counts when you press Save, also without Add.
- A press on a task that was moved or changed elsewhere says so. Before, nothing happened.

### Fixed: Record a thought and Dictate
- **The sound of a recording is removed only after PARAGON has read the note again and found every word in it.**
- A short thought that starts with "title" or "tag" is kept. Before, it was thrown away as "Nothing heard".
- After a call with PARAGON out of sight: if the iPhone does not give the microphone back, the card says so, and what you said is kept. A recording that ends early says why, on the card and in the note.
- When only a part could be written, the note says so and says where the sound is. A recording that cannot be written is announced; before, it only stood in Settings.
- The 2-hour limit no longer counts pauses.
- A voice note you rename still gets its summary. When Apple's model is busy, the summary comes later; before, the note said "No summary" for good.
- Read aloud is no longer silent on the iPhone after a recording.
- Dictate stops with a message when a call or a recording takes the microphone, and waits for your last words.

### Fixed: planning and the calendar
- Plan: changing or removing a block always takes the right one, also when the other device changed the plan. The page closes only when the block is saved.
- Changing or removing one day of a repeating time block changes that day, not the first one.
- With every calendar switched off, no events are shown. Before, all of them were.
- PARAGON notices when Calendar access is switched on or off in the settings, and says when an event could not be found or removed.
- Time Blocks moves on to the new day at midnight when it stood on today, and "Caught today" starts at nothing. Before, both kept yesterday until a restart.
- Start the day: when the plan cannot be written, your picks stay and PARAGON says why.

### Fixed: widgets, notifications and links
- **A reminder, a widget or a link that starts PARAGON opens the right page.** Before, the press could be lost while the notes were opening.
- A task ticked on a widget counts for the day you pressed it, not the day PARAGON opened, and it is ticked once only.
- Ticked tasks leave the widgets also while notes are still coming from iCloud, and every widget's number follows at once.
- Where the clocks go forward at midnight (Cairo, the Azores), tomorrow no longer counts as today.
- Links work to notes with a % in the title, and to notes called Mail, Capture, Record or Timeblock.

### Fixed: Make project
- It leaves out your template's sample tasks, and a question you have answered is not repeated.
- After a recording, with another message on the screen, the Make project page opens once you close the message. Before, nothing happened.

### New lines you may see
- "Saved. It goes into its note in a moment.": iCloud is bringing a newer Inbox; the line follows.
- "A task from Steward is in the Inbox: its project is not on this device."
- Under Details in Edit, a note you put back carries a line `put-back`. It tells your other devices to keep its tasks. Leave it.

### Ready for later
- An idea ticked on a project's map in Seedboard will tick its task here. This works from the next Seedboard on.

## Build 424 · 29 December 2026

**Projects on Today.** Fifth step of "from idea to project": Today shows each running project with how far it is, how long it has, whether it has gone quiet, and its next task with **Start the clock**. Also in: one count, one wording for a project's date, one colour for late, one mark for the clock.

### New: Projects on Today
- **A section Projects, where Next actions stood.** Before: a list of single tasks, one per project, with the project's name in small words under each. Now: one row per running project.
- **Each row says five things**: the project's name; **"5 of 8"** behind a small green bar; **"Deadline in 9 days"** behind the pennant; an orange **"Stalled 16 days"** when it has gone quiet; and its next task, with a tick circle and the button **Start the clock**.
- **Start the clock** is a full-colour copper button with the timer mark and the words. It starts the focus clock on that task. While the clock runs on that task, the same place says "The clock is running" (or "paused") and is no button.
- **The order**: late projects first, then stalled ones, then the one with the fewest days left; projects with no deadline come last, in your own order.
- **Five are shown, then "Show all 7".** The button is a small word under the fifth row; pressed, it shows every running project and turns into **Show the first 5**. Today opens with five again.
- **A project with no next task** says what it needs in grey words: "All 3 finished · No next action", "Its one open task is waiting for someone · No next action", "No next action", or "No tasks yet". It has no clock button.
- **"No tasks yet" only when the note has no task line at all.** A project whose lines are all for someday, steps, milestones or called off says "No next action". Before, such a project said "No tasks yet" in the List, the Cards and on an area's page. One wording on every screen now.
- **A milestone is never the next task.** Before, a line tagged `#milestone` could be offered as "Next:" with Start the clock.
- **A project is "late"** when its deadline has passed, or the day or the deadline of one of its open tasks has. One rule for Today's order, "2 overdue" on every row and the weekly review. Before, a project's row counted only a passed do-day while the review and Overdue also counted a passed task deadline, so the two could say different numbers.
- **A tap on the row** opens the project.
- **No running project**: the section is not there at all, no empty row.

### New: Stalled
- **"Stalled 16 days"**: a running project in which no task was finished for 14 days. When nothing was ever ticked, the days count from the day the project was made.
- **Never stalled**: a project on hold; a finished, missed, dropped or archived one; and a project whose open tasks are all waiting for someone else.
- **Ticked in another app, with no day on the tick**: such a tick may be newer than every dated one. Then the days count from the later of the last dated tick and the day the note was last changed, so one old dated tick plus newer undated ones no longer reads "Stalled 40 days". When neither day is known, the project is not called stalled.
- **Where it shows**: on Today's row, in the four views of **Projects** (By goal, List, Board, Cards) and on an area's page. Always the same orange capsule with the same words.
- **It counts as "needs a look"**: the figure on the Projects band and the Weekly review's number in the sidebar include stalled projects, and the Board puts them in **Needs a look**.
- **The weekly review** says "Stalled 16 days" on a project, where it said "No changes recently". Before, that flag looked at when the file was last changed (a corrected typing mistake reset it); now it looks at the last finished task. An area still says "No changes recently".
- **Nothing rings.** Stalled is a mark on the screen only.
- **Settings › Weekly review** reads "A project is stalled after 14 days with no task finished" (before: "Flag projects unchanged for 14 days"). The number can be changed there as before, 3 to 90.

### Changed: one count
- **"5 of 8" and "3 open" are counted one way on every screen.** Counted: the tasks at the top level of the note. Left out: steps under a task, tasks called off, repeating tasks, tasks put aside for someday, and milestones.
- Before, three counts lived side by side: a project's row counted steps too, the heading on its page ("Tasks, 6 open") counted every open line, and the weekly bars counted every ticked line. A project could say "5 of 8" in the list and "Tasks, 6 open" on its page.
- Now the same figure stands on a project's row, on Today, in the note list, on the page ("Tasks, 3 open", "5 finished", the band's "3 open tasks · 5 of 8 done"), in Goals, in the weekly review, on the Map, in the Inbox's area and project rows and in the Calendar's note rows.
- **The 8-week bars** count the same tasks, so "2 of 3" never stands beside "7 finished in 8 weeks".
- Lists of tasks (the Actions number in the sidebar, a tag's count, a section's capsule) still count the rows they show.

### Changed: one wording for a project's date
- **"Deadline in 11 days"**, "Deadline today", "Deadline 4 days over": the same words on every screen, always behind the pennant.
- Before: "Due in 11 d" and "4 d overdue" in the note list, "due 2027-01-09" on the Map, "Due 2027-01-09" behind a calendar on the project's page, a finish flag on an area's page.
- The chip on the project's page says the day too, because the date is set there: "Deadline in 11 days · 2027-01-09".

### Changed: one colour for late
- **Late is orange, everywhere.** Before: orange on project rows, red on task dates, lilac on Today's Overdue heading.
- Now the same orange on: a task's date and deadline, Today's **Overdue** heading and its count, Waiting for, the Calendar's month grid, Goals, the four views of Projects, an area's page, the Inbox, the note list, the weekly review, and the widgets.
- **Late means passed, for a task and a project alike.** On the day itself nothing is orange: "Due today" and "Deadline today" stay grey. From the next day on they are orange. A task's deadline pennant was red from the start before.
- **The date on a project's page and in the weekly review** follow the same rule: the chip reads "Deadline 4 days over" in orange (it stayed green), and the review's row says "Deadline in 11 days" behind the pennant (it showed the bare date behind a calendar, grey even when over).
- **The widgets** use exactly the app's orange (before, the system's orange, a shade off).
- **Red** now means only: something will be removed, something failed, a sync with conflicts, a recording.

### Changed: one mark for the clock
- **Start the clock is the copper timer mark, everywhere.** Before, the button on a project's or area's page had a play triangle in the note's own colour (green or pink).
- **The weekly time bar** under "Time spent" is copper (before: the note's colour). A green bar now always means "tasks finished".
- The timer mark beside "Time spent", the weekly goal chip once a goal is set, and the timer in the weekly review's hours line are copper too.

### Changed: one mark, one meaning
- **"2 overdue" has one mark, the warning triangle**, on Today, in Projects, on an area's page, in the weekly review and in the widgets. Before: a triangle in Projects, a ringed exclamation mark on an area's page, a clock with an exclamation mark in the review, and in the widgets by mistake the project's flag.
- **"Due after its goal"** is plain orange words. Before it had the triangle too, right beside "2 overdue".
- **The hourglass means waiting for someone, nothing else.** **How long** on a task's menu is plain words (it had the hourglass).
- **The clock face means a time of day, nothing else.** How long the next task takes is plain words on a project's row: "45 min" (it stood behind a clock face).
- **The stopwatch means the focus clock, nothing else.**
- **"Running" is counted one way.** The band under Projects on the iPhone says "3 running · 1 on hold". Before it said "4 running" and counted the projects on hold, while Today's heading said 3.
- **The note page** shows no "0 finished" (it could, when only steps or called-off lines were ticked).
- **The project sheet (Send as PDF)** says the same "3 of 8 tasks done" as the page; before it counted steps and repeating tasks too.

### Safe by design
- **Overdue and Due today are complete.** Every task whose day has come stands there, whatever project it belongs to, exactly as before this build. A project's row is the project's summary: it names the project's real next task, also when that task stands under Overdue or Due today (its date is orange in both places).
- So: **folding Projects away hides nothing that is due**; "Nothing due today" is true; the band's "2 overdue" and the headings do not change with "Show all"; **Move every overdue task to today / tomorrow** moves every one.
- **Each task stands once among the task lists** (From today's note, Overdue, Due today, Important), and **the number at Today counts every task for today once**. A next task with no date is a suggestion and is not counted.
- **Start the day**: while picking, every running project shows (no "Show all"), so a pick never drops out of sight. A project's row offers **Pick** for a next task that stands in no list; for one under Overdue or Due today the row says "Next: Call the insurer. Pick it under Overdue, below." A task you marked First last evening stands at the top only, whichever project it belongs to.
- **Renaming the next task in a project's row** never closes by itself: where the button stands is decided by a fixed rule (beside a short task on the iPhone, under it otherwise), not by measuring the row while you type.
- **Narrow columns and large text**: on the 220 to 280 point column of the Mac and the iPad, and at the larger text sizes, the facts move to a second line and the button stands under the task. The button never shrinks to "Start".
- **40 projects**: five rows, and "Show all 40".

### Known limits
- **The warning triangle** alone still means "needs a look" (a project, a goal, a folder), and with a number "2 overdue". Both say "look here"; it has no third meaning.
- **The Board's column "Running"** holds the running projects that need no look; the ones that do stand in **Needs a look** beside it. The two together are Today's number.
- **"Next actions"** is still said in Close the day, in Plan and in the widget's description, where it means the tasks themselves and not Today's old section.
- **Stalled and ticks without a day.** A task ticked in another app carries no day. For such a project the 14 days count from the note's last change, so a project you keep editing without finishing anything may not say Stalled.
- **A task marked "!!" with no date** that is its project's next task stands in the project's row and under Important, no date. The row is the project's summary; the list holds the task.
- **Largest text size on the iPhone:** a row's facts ("Deadline in 11 days") were not seen at the largest sizes.

## Build 423 · 29 December 2026

**Alarms you can trust.** Fourth step of "from idea to project": a date rings, a deadline rings, and the app shows a bell only when Apple Reminders really has the alarm. Also in: a project made with **Make project** takes the parts of your Project template, and **Undo** after it.

### New: alarms
- **A task with a date and no time rings at 09:00** on that day. Before: only a task with a time rang; a plain date never did.
- **A task with a time rings at that time**, as before.
- **A project's deadline rings twice: 7 days before and 1 day before, at 09:00.** Before: nothing rang before a deadline. The two alarms are reminders in a list of their own in Apple Reminders, **PARAGON Deadlines**, named like "Garden shed: deadline in 7 days (Mon 1 Feb)" and "Garden shed: deadline tomorrow (Sun 7 Feb)".
- **A bell on the task's row**, after its date, with the time it rings: a bell and **09:00**. The bell is drawn only from what Apple Reminders gave back at the last sync, and only while that time is still to come.
- **"No alarm yet"** in grey, without a bell, while a dated task has no alarm in Reminders: the date was just set, or Reminders sync is off on this device.
- **The date window says it in a sentence**: "Alarm: 09:00, in Apple Reminders." or why there is none yet.
- **A project's page** shows a bell and the two days after its deadline: "Alarm Mon 25 Jan and Sun 31 Jan, 09:00", or "No alarm yet". When you ticked or removed the reminder yourself it says "No alarm: ticked off or removed in Reminders"; when both days have gone by it says nothing.
- **Asked once on each device**: "Alarms for tasks with a date?" with **Turn on** and **Not now**. Turn on keeps Apple Reminders in step every 15 minutes on that device, the same sync as **Sync now**. Not now is remembered as your own no; the question never comes back. **Only a press on one of the two buttons is an answer**: a tap beside the card (Escape on the Mac) only puts the question off until PARAGON starts the next time. The card says where to change it later. A device where you had already chosen (on or off) is not asked.
- **Settings › Reminders sync** has a line that says where this device stands: on (and how often), off as you chose, or not chosen yet. It also says once that PARAGON cannot see whether Reminders is muted on a device or hidden by a Focus.
- **A device on an older PARAGON is named** in that place, with its build: "iPad mini is on PARAGON 422: an alarm can be lost when it syncs. This device puts it back at each sync." Nothing has to be updated for the others to work.
- **The sharing window** says that the alarms PARAGON sets are in the shared list, so the other person may hear them too.

### New: Make project
- **A made project takes the parts of your Project template.** Before: Make project wrote its own form and left your template out. Now it starts from the same template as **+ New › Project**: its headings, its lines and its facts are all there.
- **Your answers go into the matching parts.** An answer goes under the template's heading of that name, below what the template has there. **Done when** goes under your **Outcome**. The first step becomes a task under your **Tasks**, below the template's own task lines. A part your template does not have (Idea, Why, First step, What could stop it) is added in its usual place. None of your words is lost or cut.
- **Undo after Make project**, for about 10 seconds, on the message "… is a project now.": the project goes to **Removed** and the idea is back in the Inbox exactly as it was, at its old place.
- **Undo says what it did**: "… is back in the Inbox, and the project … is removed." When the Inbox changed meanwhile, the idea goes to the end of its list and the message says so.

### Changed
- **A list-name clash holds back only its own note.** Before: when a new note had the name of a list that was already in Reminders, the whole sync stopped and asked, and nothing else was synced until you answered. Now everything else is synced; the question ("Synced. One question") comes after it, with **Do it**, **Keep them apart** and **Cancel** as before. A timed sync says it once in a line and does not repeat it every 15 minutes.
- **A sync that only set alarms** says so: "3 alarms set".

### Safe by design
- **PARAGON never removes a reminder that exists because of an alarm.** A task that loses its date keeps its reminder; only PARAGON's own alarm goes.
- **Your own alarms are yours.** PARAGON keeps exactly one alarm of its own per reminder (09:00, or the task's time). An alarm you set yourself in Reminders is never moved and never removed. If you already have an alarm on that day, PARAGON adds none.
- **Never an alarm in the past.** A task due today after 09:00 gets no alarm for today, and shows no bell.
- **A deadline alarm is ticked off, never removed.** It stays open for the whole day it rings and is ticked off the day after. It is also ticked off when the deadline is taken away or the project is finished, archived or removed (a removed project at the second sync, about two minutes later, in case it was only renamed on another device). **A deadline that comes back rings again**, whichever device ticked it; a tick of your own is never undone. After it rang, a deadline reminder you move on in Reminders ("remind me tomorrow") is yours until that day is over. One you removed yourself in Reminders stays gone until the deadline moves. If the whole list is removed, the alarms are made again. Two for the same day become one; the older one stays.
- **One device makes the list "PARAGON Deadlines" first**; the others give it up to an hour, so two devices that sync in the same minute do not make a list each. A new device waits as well when another device already has the list. A device that does not sync is never waited for, and an alarm due within that hour is made at once.
- **"15 minutes before" stays yours.** An alarm you set in Reminders that counts from the due time moves with the task by itself. PARAGON never changes it, never turns it into a fixed alarm, and counts it: when it covers the day, PARAGON adds no 09:00.
- **Coming from build 422**: the alarm 422 set at a task's time is taken for PARAGON's own, so a time you change before the first sync of 423 rings once, not at the old time and the new one.
- **You move the date in Reminders**: the note takes the new date and the alarm moves with it.
- **09:00 never becomes the task's time.** If Reminders hands the alarm back as a time of day, PARAGON knows it is its own 09:00 and leaves the note's date without a time, also when you moved the day in Reminders. The price: a time of exactly 09:00 that you set in Reminders on a task without a time is not written into the note (it rings at 09:00 all the same).
- **A device that has not chosen makes no alarms** and shows what your other devices read back last, when that is newer.
- **A note named "PARAGON Deadlines"** is left out of the sync, with the reason in words.
- **Undo is as safe as the making.** The idea is written back first, the project goes after it. If PARAGON is closed in the middle, you find either the idea in the Inbox or the project; the rest is finished the next time PARAGON opens, and a line says so. Never both for good, never neither.
- **Undo never guesses.** It is offered only when PARAGON knows exactly which line left the Inbox. If the project cannot be read just now, or the Inbox is being updated from iCloud, nothing is undone, the message says why, and Undo is offered again.
- **Undo pressed twice** does nothing the second time. If the idea is in the Inbox already, it is not added again.
- **The project is made whatever the template is.** No template or an emptied one: the form of build 422. A template still coming from iCloud, or one that cannot be read: the project is made without it and the message says so.
- **Marks in your answers stay words**: an answer with "#" or "- [ ]" in it never becomes a heading or a task, also inside your template.
- **The template's facts are taken, the project's own win**: a new hidden id, the name, your deadline (a date standing in the template is not used), who it is shared with, today as its first day.

### Known limits
- **Travel to another time zone** while a device at home keeps syncing: a task with a time can ring twice, once in each zone's time. A task with only a date rings once.
- **PARAGON cannot see** whether Reminders is muted on a device or hidden by a Focus.
- **The bell follows the last sync.** After you set a date it says "No alarm yet" until the next sync (at most 15 minutes, or press Sync now).

## Build 422 · 29 December 2026

**An idea becomes a project on one page.** Third step of "from idea to project": one button, a few questions, one tap, and the project is there with its first task and its deadline.

### New
- **Make project…** on every idea. Three places: on a line under **Notes** in the Inbox (a written idea and a recorded one), on the page of a recorded thought, and on the recording page after Stop. Before: you made a new project by hand and copied the idea into it.
- **The page "Idea to project".** Your own words on top, then a **Name** (already filled in from the idea), then four short questions: **Done when**, **Why**, **First step**, **What could stop it**, and a **Deadline**. None of them has to be answered. **Cancel** on the left, a green **Make project** on the right.
- **Answer by voice** beside each question. Press it, speak, press **Stop**: your words stand in the box and you can still change them. It listens on the device; only one question listens at a time.
- **Deadline with one press**: **2 weeks**, **1 month**, **3 months** or **Pick a date…** (a calendar opens). A second press on the chosen one takes the deadline away again.
- **Shared with Anna** as a switch. On: the project is marked as shared from the start. The line under it says what still has to be done: she gets its tasks once you share its list in Apple Reminders; **Share…** on the project page says how.
- **One tap makes the lot**: the project with its hidden id, the first step as its first open task, the deadline, your answers as short chapters in the note (Idea, Done when, Why, First step, What could stop it), and the idea leaves the Inbox. A recorded thought stays where it is; the project links to it.
- **The mind map line.** When the Seedboard on the device can open a project's map, the new project gets a **Mind map** line in Material, filled with your answers. When it cannot (Seedboard missing or too old), the page says so, and nothing is promised that does not work. Today no Seedboard can do it yet, so the page says so on every device.

### Changed
- **A line to sort** has **Make project…** in its menu (right-click, or hold on the iPhone). **Turn into a note › Project**, **New note from this line… › Project** and **+ New › Project** are as they were: they make an empty project from your template.
- **The Inbox row of an idea** has its buttons on a line of their own when the words are long, so nothing is squeezed.
- **Add to a project** on the Mac says **Click a project to add it there** (before: "Tap").

### Safe by design
- **Never half.** The whole project is written in one go. If PARAGON is closed in the middle, you find either the idea still in the Inbox or the finished project; the idea's line is then taken out the next time PARAGON opens. Never both for good, never neither.
- **Never twice.** The project remembers which idea it was made from. A second press on the same idea opens the project and says "This idea is the project … already." This also holds after you rename the recorded thought, and after a line to sort got its hidden mark from the Reminders sync. The same plain words captured again more than 7 days later count as a new idea.
- **A line that changed while the page was open** (another device edited it, or the sync marked it) is found again and leaves the Inbox. If it cannot be found, the project is still made and the message says that its line is still in the Inbox.
- **A new title typed on the recording page** is taken before the page opens: the project is named after the thought as it is called now, and links to it.
- **A line that starts with a link** is only treated as a recorded thought when it is one. Any other such line goes into the project with all its words.
- **A name that is taken** makes nothing; the page says "There is a note with this name already. Give the project another name." and keeps everything you wrote.
- **Two equal lines in the Inbox**: only the one you pressed leaves.
- **Your words stay words.** A "#", a tick box, a line of dashes or the marks of a code block in an answer never turn into a heading, a task or a break in the project, and never hide the first task. Nothing is cut, also not 20,000 letters.
- **While your notes are still arriving from iCloud** nothing is made; the page says so and keeps what you wrote.

### On the Mac
- In the answer boxes **Return is a new line**; **Tab** goes to the next question; **⌘Return** makes the project; **Esc** cancels. The line with the keys stays in sight at the foot of the page.

### Under the hood
- The project carries one more hidden line, `made-from`, with the key of its idea. Older builds (421, 420) leave it alone and show the project like any other.
- The Reminders sync is untouched (that is the next release).

## Build 421 · 28 December 2026

**A project knows its things.** Second step of "from idea to project": every project has a hidden name that never changes, a place for everything that belongs to it, and other apps can hand things straight into it.

### New
- **Material on the project page.** A new panel under Tasks lists what belongs to the project and lives somewhere else, in four groups: **Mind maps**, **Files and scans**, **Pages and videos**, **Mails**. One tap on a line opens it. Before: such links were loose lines somewhere in the note.
- **Add link** and **Add file** under the list. **Add link** takes a web address (there is a **Paste** button) and says at once which group it goes to. **Add file** takes pictures and PDFs. **Add mind map** shows only once a Seedboard that can open a project's map is on the device.
- **Remove from Material**: hold a line (iPhone, iPad) or right-click it (Mac). Only the line goes, never the page, file or mail itself. The message has **Undo**.
- **Share into a project.** In any app: Share, PARAGON, then tap a project. Three taps, and the page says **Added to** and the project's name. Before: everything shared landed in the Inbox. With more than 6 projects there is a **Find a project** field; the project you changed last is on top.
- **The project chooser.** Another app can hand something to PARAGON and ask you where it belongs. PARAGON then shows **Add to a project**: tap a project, or **Inbox**, or **Cancel**. What was handed over waits for your answer, also when PARAGON is closed in between.
- **Settings › Quick capture › Hand-overs not read › Show.** When PARAGON keeps a line it could not read, the row now has **Show**. The page lists each kept line in plain words: the app it came from when that can be told, the words, the day; a line that was cut off says "Damaged, cut off half-way". **Remove** on a line asks first ("It cannot be brought back") and also removes the pictures that waited with it. Before: the row only said how many are kept, with no way to look or clear. With nothing kept the row says **None** and has no button.
- **Added to …** with **Show**. When something lands in a project, the message at the foot of the window names the project, and **Show** opens it.

### Changed
- **Links to a project survive a rename.** Before: a link found a project by its title, so it stopped working after a rename. Now: every project carries a hidden id, and links made from this build on (time blocks in the calendar) go by it.
- **What you share reaches the other devices after PARAGON was opened on the device you shared from.** The share page now says "on this device".
- **Two devices adding Material at the same moment.** Before: two changes in the same place of a note made a second copy of the note. Now: when both only added Material lines, the project gets the lines of both. A line one of them removed is never brought back.

### Fixed
- **On the Mac, Return in the share page's search field** does not save to the Inbox by accident.

### Under the hood
- A project's id is one line at the top of its note (`id: p-…`). New projects get it when they are made. Older projects get it the next time you tick a task in them, add one, rename, archive, put back or add Material; until then PARAGON works it out, the same on every device, and writes nothing.
- A copy of a project (a conflict copy) never answers to the project's id.
- Other apps can now send three more facts with a hand-over: which project, what it becomes (task, milestone or Material), and a key. The same key is never added twice, also when two devices send it. A PARAGON on build 420 files such a line in the Inbox, as before.
- A hand-over for a project that has not reached this device yet waits, and PARAGON says so once: "1 hand-over waits for its project to arrive from iCloud." After a day, and a second look, it goes to the Inbox and says so. A hand-over for an archived project goes to the Inbox and says so.
- A hand-over that waited more than a week for an update of PARAGON is not acted on as if it were new: it goes to the Inbox with its day.
- PARAGON's small file for the other apps now says it understands `targetID`, `key` and `pickProject`.

## Build 420 · 28 December 2026

**Safe hand-overs.** The ground under "from idea to project": what other apps hand to PARAGON is never lost. Nothing looks different, except one new line in Settings.

### New
- **Settings › Quick capture › Hand-overs not read.** It says **None**, or how many are kept, for example **2 kept**. The line under it says what that means, and whether one is damaged (cut off half-way) and can never be read.

### Fixed
- **A hand-over PARAGON could not read was thrown away.** Other apps hand lines to PARAGON: Share, Seedboard, Packing and Beast Mode. Before: a line PARAGON could not read (a newer kind, or a line cut off half-way) was dropped without a word. Now: it is kept in a file of its own, counted in Settings, and tried again each time PARAGON opens. After an update that can read it, it is taken in like any other.
- **Pictures that wait for such a line** are kept too. Before: they were cleared away after a day.
- **A new line is never glued onto half a line.** Before: when a waiting line was cut off half-way, the next one was written straight after it and both were unreadable. Now: the next one starts on its own line.
- **A line that has to wait keeps everything in it.** Before: a line that could not be filed yet was written again in PARAGON's own words, and anything a newer app had added was lost. Now: it goes back exactly as it came.
- **A line break in a title could lose a note's facts.** Before: a title pasted or dictated with a line break was written over two lines, and the note then lost its title, its due day and its status. Now: the break becomes a space. The same goes for every other fact at the top of a note. A title that an older build already broke this way (also on a device still on build 419) is read whole again.
- **Pictures and PDFs in an archived note.** Before: after Archive they no longer showed, because only the note moves and its links pointed at the wrong place. Now: they show, also in notes archived long ago, and after Put back. The words in the note are not changed.

### Under the hood
- PARAGON writes a small file that Seedboard and PomoTimer can read: which build it is and what it understands. Today it says "nothing yet". The coming releases use it, so a button in another app is only offered when this PARAGON can take what it sends.

## Build 419 · 26 December 2026

**Quicker, and one word for one thing.** The last part of the code check of 25 December (its numbers are in brackets).

### Quicker (37, 38, 39)
Measured on 3,000 invented notes on the Mac; your own notes may differ.
- **Goals.** Before: the page needed 11.9 seconds to work out. Now: 5 thousandths of a second.
- **Ticking or saving.** Before: about 0.4 seconds of work each time for the projects list. Now: under a hundredth.
- **Calendar, month.** Before: 1.1 seconds. Now: about a tenth.
- **All actions.** Before: 0.08 seconds at every redraw. Now: only when something changed.
- **Search** waits a fifth of a second after a letter, so typing does not stutter. Return searches at once.
- **Looking for changes from other devices** no longer holds up the screen.

### Changed
- **"Remove" everywhere (51).** Before: some buttons said Delete and the list was called Deleted. Now: Remove, and the list is called **Removed**. It works as before: 30 days, and Put back.
- **Escape is Cancel (52)** in every window where you change something. The main button is in full colour.
- **Close notes folder… (52)** is no longer red, and asks first. Your notes stay where they are.
- **A mark means one thing (54).** Safety has a lock; it had a tick, which means done. "Where did it go?" has an arrow that turns back, and loose notes on the Map have a dashed ring; both had a question mark, which means Ask your notes.

### Fixed
- **Dates that do not exist (56).** Before: a date such as 31 February meant one day in one place and another day elsewhere. Now: it is the last day of that month everywhere. Dates are also right when a device uses another calendar.
- **Odd or very long text (56)** can no longer make PARAGON hang, and a message from Financial Steward that cannot be read is set aside after 30 days.

### Under the hood
- The app's largest file is 320 lines shorter (57): messages, moving between pages and the state of the notes folder have files of their own. Nothing works differently.

## Build 418 · 26 December 2026

**What PARAGON says is true, and backups are whole.** Twelve repairs, from the code check of 25 December (its numbers are in brackets).

### Fixed
- **Numbers that did not match their lists (26).** Before: "Due by today" left out tasks that only had a deadline, and a task in today's note could count twice. Now: every task counts once, and the number is what you see. Small steps no longer count in the Inbox number.
- **"Done" and "Added" were said before anything was saved (27).** Now: PARAGON says it only when it is true.
- **A repeating task on the 31st became the 28th for ever (41).** Now: it comes back to the 31st. Taking a tick back also takes away the next copy, if you have not changed it.
- **Backups (30, 40).** Before: a device still waiting for iCloud could make a partial copy and count the day as done. Now: it waits, at most an hour, and Settings says how many notes are missing. Putting a backup back no longer freezes PARAGON, and what you put back stays, also in Apple Reminders. Of one day, the newest five copies of each kind are kept, plus the one from before your first restore.
- **Doubles such as "2026-12-25 2" (31).** Before: a device that had been away made today's note before iCloud had brought the real one. Now: it waits until iCloud has reported.
- **Ordering a list or moving a box on the Map made a note look freshly changed (32).** Now: "not changed for 30 days" looks at real changes only.
- **Finding the note again (43).** On the iPhone, Back after Rename or Archive no longer shows an empty page. A note chosen in the iPhone's own search opens even when PARAGON was closed. Work titles stay hidden in the recent list while Work is hidden.
- **Text stays exactly as it was (46).** PARAGON no longer tidies the lines at the top of a note that it does not know. A note written by an old program with other letter codes is shown but not changed.
- **Two devices changing the same small thing (47).** Work notes, templates, saved searches, tags and settings changed on two devices at once are now brought together. Before, one version was lost silently.
- **Smaller ones (48).** Capture shows "Saving…" and waits at most five seconds for the place. Short blocks stand side by side. A time block that could not be saved stays open. The order of pictures is kept. A standard template you removed stays removed.
- **A note that cannot be saved right now says so** and is tried again every ten seconds, also while it is open.

### New
- **Settings › About › Details › Last starts (35)** shows how long the last five starts took, and crash reports from Apple, if any. They stay on your device; **Share** sends them only when you press it. This is to find out why the iPad closed itself on 24 December.

## Build 417 · 25 December 2026

**Apple Reminders, widgets and captures can be trusted.** Nine repairs, from the code check of 25 December (its numbers are in brackets).

### Fixed
- **On the Mac, captures sent by other apps never arrived (18).** Before: PARAGON looked in a folder that macOS does not let it read. Now: it looks in the right one. An app that still uses the old folder needs its own small change first.
- **Three widgets showed yesterday's list as today's (19).** Now: they say "From an earlier day. Tap to refresh." from midnight on.
- **A tick, a new title or a new date made in Apple Reminders was undone when your other device synced first (20).** Now: the newer change is kept, and when both sides changed, the sync says so.
- **The sync stopped without a lasting word after you removed a few tasks (21).** Now: tasks you removed yourself on this device, up to 20, no longer stop it. When it does stop to ask, "Sync stopped to ask you" stays on the sync ring's panel and in Settings until a sync is finished.
- **One reminder that could not be written stopped the whole sync, every time (22).** Now: that one is named, the others go on, and the next sync tries it again.
- **Renaming a note made a second list in Reminders (23).** Now: the list itself gets the new name. A shared list, or one whose new name is taken, keeps its old name and stays linked.
- **Things that came back or stayed (24).** A task whose reminder is missing is cancelled only when it is still missing at a later sync, at least two minutes on. A note you archive or remove during a sync no longer comes back at its old place. A note that is gone is reported once, and its reminders stay in Apple Reminders.
- **Two notes with the same list name: one was left out, and only the report said so (25).** Now: the note itself says it, and the sync line adds, for example, "1 to look at".
- **Smaller ones (49).** Shortcuts waits until your notes are open. A new device waits until Apple Reminders has arrived, at most an hour, before it makes lists that your other devices already have. A reminder's time is right when it was set in another time zone. A tick on a widget that could not be kept says "Not ticked. Open PARAGON to tick it."

### Good to know
- **Update every device before you rename a note that syncs with Reminders.** A device with an older build still makes a second list.

## Build 416 · 25 December 2026

**Notes keep every word.** Ten repairs, from the code check of 25 December (its numbers are in brackets).

### Fixed
- **Your own lines under "Plan" in a daily note vanished (4).** Before: at the next change of a time block, everything you had typed there that was not a block was thrown away. Now: only the block lines change; your own lines stay. A line of yours that only begins with a time, such as "14:00-15:00 dentist went fine" further down, is no longer pulled into the plan.
- **Moving a task could delete a line of text and double a small step (5).** Now: exactly the task goes, with its small steps and what is indented under it. Everything else stays where it is. Removing a task in the Inbox works the same way, and Undo brings all of it back.
- **"Make a note" threw the small steps and the date away (6).** Now: they go into the new note, and the message at the foot has **Undo**.
- **Emptying a searched list of Deleted removed everything (7).** Before: with a search, the question said "2" but all notes went. Now: only the notes on the list go, the message says how many stay, and a note that could not be removed is named. Removing one note for good asks first.
- **Quick capture closed while you were typing the next thought (11).** Now: it closes only when the field is empty.
- **A template still on its way from iCloud opened empty, and one letter replaced the real one (14).** Now: the page says that the template is still coming, and opens it when it is here.
- **A note that could not be saved was marked as saved (15).** This happened when you left the note or folded Details. Now: your words stay, and PARAGON tries again every ten seconds. If PARAGON is closed meanwhile, the words come back at the next start. When two notes are open on the Mac, both are saved before PARAGON closes.
- **The "add a task" line was emptied even when the task was not saved (16).** Now: the words stay until it is saved. New note stays open and says why when the name is taken, and a swipe down no longer closes it with words in it.
- **Ticks on a widget could get lost (17).** Before: a tick was lost when its project had been renamed or moved, or when it was more than a day old. Some repeating tasks were ticked twice. Now: PARAGON finds the task, and tells you when a tick could not be made.
- **One slip, no way back (34).** The bin on a note in the Inbox now has **Undo** for eight seconds. Return on the filing page files only when you have typed something. "Choose a folder" and "Keep it on this iPhone" can no longer be pressed together.

## Build 415 · 25 December 2026

**Record a Thought never loses what you said.** Nine repairs to the voice recorder, from the code check of 25 December (its numbers are in brackets).

### Fixed
- **A recording could vanish in the half minute after Stop (1).** Before: the sound was deleted at Stop, and the note was saved only after the summary, up to half a minute later. If the iPhone closed PARAGON in between, both were gone. Now: the sound and the words stay on the device until the note is saved. If PARAGON is closed meanwhile, the note is made the next time it opens.
- **After a call, an alarm, Siri or a change of microphone, the card said "Listening" but nothing was recorded (2).** Now: the clock stands still, the card says why, and the recording goes on by itself when the microphone is free. If the microphone does not come back, the recording is stopped, what you said is saved, and PARAGON tells you.
- **Closing Quick capture could silence a running recording (3).** Now: Quick capture only switches off the sound it switched on itself.
- **A recording with a title that already existed got no note (8).** Before: it became one long line in the Inbox. Every repeat of the same meeting was hit. Now: the new note gets the date in its title, "Standup 2026-12-25", and a number if needed.
- **When Apple's speech-to-text stopped early, the note held only the first part (9).** Now: PARAGON notices, and writes the words again from the sound.
- **Kept recordings could wait for ever (10).** Before: every sound got 90 seconds to become words, too little for a long one, and no screen showed what was waiting. Now: a recording gets as much time as it is long, and at least 90 seconds. After three tries it waits for you. A recording with no words says so and goes after 7 days. A sound that cannot be read is never deleted by PARAGON.
- **Swedish was written as English nonsense (28).** Before: when Apple's newer speech model had no Swedish, English was used without a word. Now: Apple's Swedish dictation is used. If a language cannot be written on the device at all, the card and Settings say so.
- **The summary of a long thought covered only the first seven minutes or so (29).** Now: a long thought is read whole, in parts, for the summary and the tasks. This can take longer, so the summary more often arrives a little after the note.
- **Smaller ones (45).** A "Listening" card left on the Lock Screen by a closed PARAGON goes away. A second Stop no longer removes the "Saved" card. If the note is saved but the Inbox is not, PARAGON says so. A late summary that could not be written is tried again. If Apple's model skips a part, the summary says so. Kept sound takes about 115 MB an hour, before about 700 MB. A quick double press starts only one recording. The list "What the last presses did" no longer shows titles.

### New
- **Settings › Voice › Recordings waiting.** Shows only when a recording is not a note yet, or its sound could not be read. Each has **Try again**, **Share** and **Remove**.
- **The recording page and the Mac's card name the language**: "Listening · Inbox · Swedish".
- **"Kept, not filed yet"** on the card, when the note is made later. Before, it said "Nothing saved".

## Build 414 · 25 December 2026

**Ten repairs behind the scenes, so that nothing you write or save gets lost between your devices.** Nothing looks different; a few messages are new.

### Fixed
- **Saved searches, unused tags and "first" marks could be wiped by another device.** Before: a device that had not yet received these small lists from iCloud (a new iPhone, or an iPad not opened for days) read them as empty. The next time you saved a search, made a tag or marked an action as first there, the empty list — plus your one new row — replaced what the other devices had. Now: while a list is still coming from iCloud, nothing is written over it. You read **"Your saved searches are still coming from iCloud, so nothing was changed. Try again in a moment."** (the same for tags and for the marks of the day), and PARAGON asks iCloud for the list at once. When it has arrived, it shows by itself within about ten seconds.
- **The settings of the notes folder could be replaced by the standard ones.** Before: when the folder's settings had not arrived on a device yet, PARAGON quietly used the standard settings — and the first setting you changed there wrote those standard settings over your own folder names and sync choices on every device. It could also make empty "Projects", "Areas" … folders beside your real ones. Now: the standard settings only stand in until the real ones arrive, nothing is written over them, no folders are made, and a change made in that moment says **"… are still coming from iCloud, so the change was not saved. Try again in a moment."**
- **A note changed on another device could be written over when that device's clock ran behind.** Before: a save was only stopped when the file was *newer* than what PARAGON had open. A version from a device whose clock is a minute behind (or a note put back from a backup) carries an *older* date and was written over in the seconds before PARAGON read it. Now: any other date counts as another version. Your change and the other one are put together, or yours is kept as a copy beside the note, as it always was for newer files.
- **Renaming, archiving and deleting a note could bring the old note back as a second one.** Before: PARAGON wrote a new file and removed the old one. To iCloud that is "a note deleted, an unrelated note made" — so a change made to the note on another device while it was offline brought the old note back, and an app closed between the two steps left the note twice. Now: the note is *moved*, and stays one file all the way. The same for **Put back** from Deleted and from the Archive.
- **Renaming a note made the app stand still.** Before: every rename first made a safety copy of all your notes while everything waited — seconds with many notes. Now: the copy is made in the background and the rename follows the moment it is done; the app stays usable. If a Reminders sync is running in that moment, the rename waits for it to finish.
- **Put back could land on a note that was still arriving.** Before: Put back only looked for a note that was fully on the device; a note of the same name still on its way from iCloud was missed, and the two collided. Now: a note on its way counts too, and the one you put back is named **"… (restored)"**.
- **A backup that was cut off half-way was offered like a whole one.** Before: when the app closed (or the disk filled) in the middle of a safety copy, the half copy stood in **Settings › Backups** like any other and could be chosen for a restore. Now: a copy carries a mark until its last file is in; a marked copy is never listed or offered, and is cleared away after a day.
- **A failed daily backup still counted as "done for today".** Before: when the day's copy failed, the day was ticked off anyway and nothing was tried again until tomorrow. Now: the day stays open, PARAGON tries again after a quarter of an hour, and tells you once: **"The backup could not be saved: … PARAGON tries again in a quarter of an hour."**
- **"Saved" was said for a capture that was not saved.** Before: when a line you captured could not be put into the waiting list (no notes folder open, or its note still coming from iCloud), a failure there was swallowed and the message still read "Saved". Now: "Saved" only shows when it is; otherwise you read **"NOT saved: "…" could not be kept. Copy it somewhere safe and try again."** — with your words in the message. In the capture window your words also stay in the field (**"NOT saved. Your words are still here."**); Send Mail to PARAGON says how many mails could not be saved; Siri and Shortcuts no longer answer "Added" for a line that is nowhere; a voice note says **"NOT saved"** on its card and the words are in the app's message, to copy; Start my day keeps the words in its field.
- **After a save that failed, the editor thought everything was saved.** Before: the error showed once, the note counted as saved, nothing tried again, and leaving the note dropped what you had typed. Now: the note stays unsaved; the next key, the next pause and leaving the note all try again.
- **Tasks ticked on a widget could be lost when PARAGON was closed in that second.** Before: PARAGON emptied the widget's list of ticks first and wrote them into your notes afterwards. Now: the ticks stay on disk until they are in the notes; a tick from a run that was stopped is finished at the next start — unless it is more than a day old, then it is dropped rather than ticked days late.
- **A tag that could not be remembered said nothing.** Before: making a tag, or renaming one, could fail to update the list of tags not used yet, without a word. Now: it says so.

- **Typing in a note that another device removed in that moment was dropped without a word.** Before: when the note you were typing in vanished from the folder (removed or renamed elsewhere), the save simply did nothing. Now: what you typed is kept as a copy — **"… is no longer in your notes folder … What you typed is kept as "… (conflict …)"."**

### Changed
- **Start never waits for iCloud any more.** Five more places that could wait for a file from iCloud while PARAGON opened (the folder's settings, the small lists, notes in Deleted, the snippets, the list of templates) now ask iCloud and go on. What is not here yet shows up when it arrives.
- **Reminders sync waits for the folder's settings.** Before: on a device where the settings had not arrived yet, a sync ran on the standard settings (other lists, nothing kept apart). Now: it waits and says **"Reminders sync waits: this folder's settings are still coming from iCloud."**
- **A note in Deleted always keeps its 30 days.** The day a note went into Deleted is now also read from its file name, so a note whose "deleted" line is missing can never be cleared out early.

### Not changed
- **PARAGON still reads all your notes before it shows the first screen.** With very many notes that can take a moment. Reading them in the background is a bigger change to how the app opens and is left for the code check that follows this build.
- **A brand-new device in its first minutes.** Before iCloud has even told a new iPhone that the hidden settings folder exists, PARAGON cannot know the lists are coming and treats them as never made. The protection above starts the moment iCloud names the files.
- **Everyday saves are not yet announced to iCloud beforehand** (the way moving the whole folder is). The date check above and the conflict copies are the safety net. A change for the code check.
- The iPad closing once right at opening on 24 December is still not explained (no report at Apple). The start changes above take away five possible waits, but nothing proves they were the cause.

## Build 413 · 24 December 2026

**The Safety warning goes away by itself.**

### Fixed
- **"Safety: …" at the foot of the side bar stayed after every device was updated.** Before (412): the warning should have gone by itself when the last device reported its new build, but it stayed until you pressed it. PARAGON noticed a new device's line, yet missed the line of a device it already knew when iCloud changed it. Now: while the warning shows, PARAGON looks at the devices' lines every 5 seconds, so the warning — and the Devices line in Settings › Safety check — goes green within about 5 seconds of the new build arriving. When nothing warns, nothing is looked at.

## Build 412 · 24 December 2026

**The Devices line updates by itself.**

### Changed
- **Settings › Safety check › Devices.** Before: after you updated another device, the line here stayed orange until you closed and opened Settings again, or for up to 5 minutes. Now: about a second after the other device's build arrives through iCloud, the line reads again by itself and turns green — with Settings open or not. The orange **!** at the top of the side bar follows in the same moment.

## Build 411 · 24 December 2026

**Every device says which build it really runs.**

### Fixed
- **"iPad mini runs PARAGON 405" although it ran 410.** Before: each device writes one small line into the notes folder — its name and its build — when PARAGON opens. A device that had been away for days (the iPad, 10 days) found its own old line still waiting in iCloud, wrote nothing, and never tried again. So **Settings › Safety check › Devices** on the other devices went on saying it ran the old build and asked you to update it. Now: PARAGON waits up to 20 seconds for that line, and tries again every minute (up to 10 times) until it is written, and again each time you come back to the app. Open PARAGON 411 once on the iPad; a few minutes later the Devices line on the Mac turns green.
- **A Steward event with no plan.** Before: a project linked to a Finance Steward event read "Planned 0 kr · spent 6 400 kr", because Steward's events have no plan any more. Now: it reads **Spent 6 400 kr**. An event that has a plan reads as before.

### Not changed
- The iPad closing once right at opening on 24 December is not explained yet: Apple has no report of it, and it opened at the second try. Nothing was changed for it.

## Build 410 · 21 December 2026

**Your time against last week, a clock that asks first, and a calmer project page.**

### New
- **This week against last week.** Before: **Where my time went** (Weekly review, step 8) showed only this week's hours per area. Now: each area has an arrow beside its hours — up = more than the week before, down = less, **=** the same — and under the hours a few words, for example **last week 2 h** or **none last week**. An area you gave time last week but none this week stays in the list with an empty bar and a down arrow. **Not in an area** gets its arrow too. Looking at an older week, the words say **the week before**.
- **A new clock asks first.** Before: starting a clock while another one ran stopped the old one at once and only said so afterwards. Now: a question comes first — **The clock is running on "Garden shed". Start it on "Write the offer" instead? Its 25 min so far are written under Worked first.** **Switch the clock** does that; **Keep it running** leaves everything as it was. Starting the clock on the same thing again asks nothing (a paused clock just goes on). Siri still switches without asking, since there is no screen to ask on.
- **More… on a project's page.** Before: a project's page showed every chip, set or not — "Set a deadline…", "Serves…", "Tags…", "Person…", "Share…" and the rest, up to 13 in a row. Now: the chips you haven't set wait behind one **More…** button; a press shows them all, **Fewer** folds them again. What the project already has (its area, goal, deadline, tags…) still shows at once.

### Changed
- **The Time spent line sets the weekly goal.** Before: the line "Time spent: 2 h 10 min of 5 h this week" and a separate chip "Goal: 5 h a week" sat side by side. Now: the chip is gone; tap the line itself for the same list of hours. Its first line ends in **Set a goal…** or **Change…**, so you can see it is a button. A project with no time and no goal yet keeps **Set a weekly time goal…** (behind **More…**).
- **"Start the clock" everywhere.** Before: the task menu said **Focus on this**, the swipe button **Focus**, the One thing page **Start focus**, and Siri **Start Focus**. Now: all of them say **Start the clock**, the same words as on a project's page. "Start the clock in PARAGON" works with Siri; the old phrases still work too.

### Fixed
- **A renamed project keeps its clock's name.** Before: renaming a project while its clock ran left the old name in the clock bar, the Mac menu bar and the Lock Screen until you stopped. Now: they show the new name at once, also when it was renamed on another device.
- **The areas and "Not in an area" always add up.** Before: the two came from two different counts, so a project in two areas, or a line typed by hand, could make them add up to more or less than the clock really ran. Now: one count; each stretch of time is in one area at most, and whatever is left is **Not in an area**.
- **Where my time went is worked out once,** together with the time count, not again on every redraw of the review — the review scrolls more smoothly with many notes.

## Build 409 · 21 December 2026

**Where your time went, a clock on every project, and hours a week to aim for.**

### New
- **Where my time went.** Before: step 8 of the Weekly review ("Look back at the week") said only how long the focus clock ran in all. Now: under that line, a box **Where my time went** shows the hours of the week per area, as a bar in the area pink, most first. An area inside another area counts in the outer one. **Not in an area** holds the rest: tasks in the Inbox, projects without an area, blocks of the day's plan. Tap a row to open that area. The arrows of step 8 move it to earlier weeks too.
- **Start the clock on a project or an area.** Before: the focus clock started only from a task's menu (**Focus on this**), and it was hard to find. Now: a project's or an area's page has a full-colour **Start the clock** button beside **Time spent**. It times the whole project, not one task. While it runs there, the button reads **Stop the clock**. When you stop, the question has no **Done, tick it off**, because there is no task to tick; **Save the time** writes it into today's note, with the project's link, so it counts in **Time spent**.
- **Weekly time goal.** Before: no way to say how much time a project should get. Now: **Set a weekly time goal…** on a project's or an area's page offers 30 min to 20 h a week. With a goal, the time line reads, for example, **Time spent: 2 h 10 min of 5 h this week**, with a thin bar in the note's colour, then **14 h 5 min in all** below. It says **· reached** once the goal is met. The goal is kept in the note as `week-hours: 5`, so Obsidian shows it too. **No weekly goal** takes it away.
- **Weekly time goals in the review.** Step 8 lists every open project and area with a goal, furthest behind first, for example **Garden shed 2 h 10 min of 5 h**. A reached goal shows a tick in place of the stopwatch.

### Changed
- **The Time spent line shows as soon as a goal is set**, as "0 min of 5 h this week". Before: it showed only once some time had been written.

## Build 408 · 21 December 2026

**Your notes from early December: time spent per project, a clearer recording page, and the Training line on the iPad.**

### New
- **Time spent on a project, area and goal.** Before: the focus clock wrote its time only under **Worked** in the day's note, with the task's name. Now: when the task lives in a project, an area or a goal, the line also names that note, for example `- 08:02-08:54 Write the offer · [[Garden shed]]`. The page of that note shows one line, for example **Time spent: 2 h 10 min this week · 14 h 5 min in all**, with the stopwatch mark.
- **The time adds up.** Time on a project also counts for its area and its goal, and on up to the aspiration. A week runs Monday to Sunday. With no time this week the line says only the total; with no time at all there is no line.
- **Your own lines count too.** A line you type under **Worked** with a link, like `- 09:00-10:00 Sorted the [[Garden shed]] papers`, counts for that note. Lines written before this build have no link and are not counted for any project.
- **Renamed projects keep their time**, through the old names the project remembers since build 407.
- **Archived projects keep counting** for their area and goal, and their own page still shows their time.
- **"still counting"** ends the line while notes are still coming from iCloud, so a number that is too low never looks final.
- **A clock that runs while you rename or archive the project** still writes its time to that project.

### Changed
- **Skip is a small pink pill.** Before: the plain grey word "Skip" on each card of the recording page. Now: a small pink pill, so it reads as a button.
- **"Skipped" is pink.** Before: grey. Now: pink and bold, the same pink as Skip.
- **The Create button says what it makes.** Before: a small "+ Create" button. Now: a bigger full-colour button with the thing's icon: **Create action** (task circle), **Create meeting** (calendar) or **Create note** (page). Your pick 2 of 3.
- **Made cards show what they are.** Before: after **Create** or **Create all**, every made card showed the same tick, only in green, blue or orange. Now: an open task circle for an action (the same circle a task has everywhere in PARAGON), a calendar for a meeting, a page for a note, still in their colours. The card's own label shows the open circle for an action too (was a ticked circle, which elsewhere means done).

### Fixed
- **The Training line on the iPad.** Before: the iPad showed no **Training:** line on Today, because AMS Triathlon Training keeps today's session only on the device where it was opened. Now: PARAGON also reads the copy that iCloud Keychain brings from your other devices, and the newest one wins. This works once Triathlon Training writes that shared copy (its next release).

## Build 407 · 17 December 2026

**A wish in Finance Steward can belong to a project.**

### New
- **Wishes on the project page.** Before: a project page showed only the Steward event it is linked to. Now: in Finance Steward 1.9.1 or newer you can link a wish in **Thinking about it** to a project. The project's page then shows it as a small fact, for example **Thinking about it in Steward · New tent · 4 500 kr**. The amount is in whole kronor; a wish with no amount shows only its name. One fact per wish.
- **Open the wish in Steward.** Press the fact and Steward opens at that wish. The project's menu (on its page and on its row) also has **Open the wish in Steward**, under **Open in Steward**. With two or more wishes each item carries the wish's name.
- **Nothing changes with an older Steward.** Its list has no wishes, and PARAGON reads it as before.
- **A planned wish says so.** A wish you have planned in Steward shows **Planned in Steward · Bike · 9 000 kr**; a wish you are only thinking about shows **Thinking about it in Steward · …**.
- **The wish follows the project.** Before: a wish was found only at the project's file name, so renaming or archiving the project lost it. Now: the project remembers its old names (a line `former-paths:` in its settings block) and tells Steward, so the wish stays with it.
- **Long names are cut.** A wish name longer than 28 letters ends with "…", so the fact never makes the page wider on the iPhone.
- **On an archived project** the menu does not offer **Open the wish in Steward**, as it does not offer **Open in Steward**.

### Fixed
- **Open in Steward never fails silently.** Before: when Finance Steward was not installed (or too old), pressing **Open in Steward**, **Steward event** or **Make a Steward event** did nothing. Now PARAGON says "Finance Steward is not on this device." The same for the new wish fact and menu item.

## Build 406 · 15 December 2026

**How it works is now a picture guide: one picture of the real screen and a few short lines for each part.**

### Changed
- **How it works is short now.** Before: 13 long parts with 10,255 words, mostly paragraphs. Now: 32 short parts with 2,899 words. Each part has 3 to 7 lines of one sentence each. No paragraphs.
- **A picture for each part that has a screen.** Before: 10 pictures, 6 of them from before build 400 (they still showed the old magnifier button and the small tab icons). Now: 23 pictures, each by day and by night; it follows your device's look. 9 parts have no screen of their own (for example Widgets, Siri and Keys on the Mac); they have lines only.
- **New pictures:** the start screen, Catch a thought, the Inbox, Today, One thing, Picking for the day, Plan, Focus, Close the day, a project note, a goal, Browse, Settings and the live recording page.
- **Pictures taken again** (they were out of date): the task menu, Weekly review, Jump, the Map and Where did it go?.
- **Numbered circles.** Before: no picture had marks. Now: busy pictures carry small black circles with a number (white at night). The line that starts with the same number says what that thing does. 65 circles on 18 pictures.
- **Tap to see it bigger.** Before: a press showed the picture alone in a small sheet. Now: a capsule **Tap to see it bigger** sits under each picture. A tap shows the picture as large as the screen allows, with its circles and all its lines beside it (or under it on the iPhone). **Done** closes it; on the Mac, Escape does too. On the iPad it fills the screen (before, a small sheet).
- **The old long text is kept.** Every detail of the old How it works is now in **Every detail**, in the chapter **The guide in long form (until build 405)**. Nothing was lost.
- **About This Screen still finds its part.** The parts have new numbers; Help › About This Screen and the **About** line on the iPhone open the right one (for example Today is part 5, Weekly review part 15).
- **Signs in this app** has 25 signs now (before: 14). New: the numbered circle, **Tap to see it bigger**, the sync ring colours, the amber **!**, the red deadline flag, the pie of small steps, the dashed chip, copper brown, coral, the red recording dot and the filled review chip.
- **Numbered lines in Every detail and What's new** now stand one under the other. Before, lines such as "1. Empty the inbox." were run together into one paragraph.

### Fixed
- **The iPhone tab bar drew its icons again and again.** Before: each redraw of the bar made a new picture of each icon. Now: each icon is drawn once and then reused. Nothing looks different; it is a guard against the slow-down that hit two other apps.

## Build 405 · 14 December 2026

**Record a meeting from the calendar, Ask your notes, and question boxes that look like PARAGON.**

### New
- **Record notes on a meeting.** Before: you started a recording by hand and filed the notes yourself. Now: hold (iPhone) or right-click (Mac) a meeting in Today, Plan or a daily note, and choose **Record notes**. It sits above **Open in Calendar**. Time blocks do not have it. It shows only when PARAGON may read your calendar.
- **A blue Record button while the meeting is on.** From 15 minutes before the start until the end, the meeting row shows a blue **Record** button with a microphone. It does the same as **Record notes**. All-day events and time blocks do not get it.
- **The meeting box.** When the recording starts, a blue box shows the meeting name. It shows who is invited: "With Anna Berg, Lars Ek". It shows at most 4 names, then "+ 2 more". If nobody else is invited it says "No one else is invited."
- **Earlier notes about the meeting.** Under **Earlier notes** the box shows up to 3 lines, as "Note title: line". If there is nothing, it says "Nothing earlier about this meeting."
- **Where the notes go.** The last line of the box says "Goes to: <project>", "Goes to: Inbox" or "Goes to: Today".
- **PARAGON finds the project by itself.** The project has the same name as the meeting, or its name is inside the meeting name, or the meeting name is inside exactly one project name. Only open projects count. The name needs at least 4 letters, as whole words. The longest match wins.
- **With a project, the words change.** The page says "Listening · <project>" and then "Saved to <project>". The last line says "Recorded 5:00 · saved to <project>". The Lock Screen card says "Listening · <project>" and "Saved to <project>". The cards name the project too.
- **Filing a meeting.** The meeting note stays in Resources, with the tag meeting, **Decisions** and **Actions**. Its title is the meeting name. It gets a `related:` line with the project and a line "With: …" for the people. Its actions and a link line "[[name]] — meeting, 5:00" go into the project note, not into the Inbox. If the project is gone, they go to the Inbox. A recording of any length is a meeting note here.
- **Stop to Today still wins.** If you chose to stop to Today, the notes go to Today, not to the project.
- **Words when it cannot start.** "A recording is running. Stop it first, then press Record notes again." "Recording could not start: <reason>". "Record notes needs iOS 26 or newer."
- **Ask your notes.** Before: you could only search for words. Now: ask a question in plain words and get an answer written from your notes. The answer is written on this device. Nothing leaves it. It uses Apple's on-device model.
- **Three ways to open it.** In Jump, type "Ask your notes: " and your question. On the iPhone, a tile under the search field in Browse. On the Mac, **Go › Ask Your Notes…**, key Shift-Command-A, also on the All keys card **Find**.
- **How it answers.** The page says **Ask a question about your notes** and has the button **Ask**. It says "Reading N notes…" while it works. The answer stands above **From these notes**, a list of the notes it used. Press **Done** to close.
- **What it reads.** At most 8 notes, 4,800 letters in all, 1,500 letters from each note. Notes in Work are left out. If the notes do not say it, the answer is "The notes do not say."
- **Time limit.** It stops after 90 seconds and tries once more with the 3 best notes.
- **When it cannot answer.** "No notes mention this." If Apple's model is not on the device: "Apple's on-device model is not available on this device — here are the notes that fit". If it fails this time: "The on-device model could not write an answer this time — here are the notes that fit". You still get the list of notes.
- **Question boxes are cards now.** Before: the plain Apple box with grey buttons. Now: a PARAGON card on a dimmed page. The main answer is a full-colour button, and **Return** presses it. A button that deletes is full red. The quiet answer, **Cancel** or similar, is **Escape**, or a tap on the dimmed page.
- **These questions are cards.** "Mark the project done?" and "Move the event too?". "Delete all N for good?". Delete from Apple Calendar. "Throw away this thought?". Delete template. Reset the Map boxes. Delete note, in the note and in the list. Delete tag everywhere. Restore backup. "Make N tasks?".

### Fixed
- **"+ Create" broke its word in two ("Cre-" and "ate").** Found when you tried the Action Button on 14 December, on an iPhone with big text. Now the kind buttons, **Skip** and **Create** stay on one line when they fit. If they do not fit, **Skip** and **Create** move to their own line, on the right. A button word never breaks.

### Before / Now
- Before: a recording of a meeting was a loose note in the Inbox. Now: it knows the meeting, the people and the project, and files into the project.
- Before: a question about your notes needed you to read the search results. Now: one answer, with the notes it came from.
- Before: question boxes looked different from the rest of PARAGON. Now: one card for all of them.

### Unchanged
- Boxes with a text field, error boxes, the safety boxes for sync, the Planner tap-to-place menu and removing a goal number keep Apple's look.
- A recording that is not started from a meeting works as before.

### Signs
- **Blue Record button on a meeting row:** the meeting is on now (from 15 minutes before the start until the end). Press it to record notes.
- **meeting blue on the meeting box:** it belongs to a meeting.
- **wine-red speech bubble with a question mark:** Ask your notes.

### Not proven yet
- Tests: the meeting rules (4 data tests) and the Ask rules are green. The screen test for Ask is written but not run. The question card for "Delete all N for good?" has a screen test.
- Not seen yet: a real recording from a meeting on the iPhone and the Mac, Ask your notes on a real iPhone, and the question card on the Mac (it must cover only the detail column).
- Known limit: a meeting whose sound is kept with no words is filed at the next start, and goes to the Inbox, not to the project.

## Build 404 · 14 December 2026

**Task words with a link now show only the words, underlined, and a click opens the link.**

### Fixed
- **Mail lines were raw and could not be clicked.** Found when you tried build 403 on 14 December. The lines made by Send Mail to PARAGON showed the square brackets and the long address, and a click did nothing. Now only the words show, and a click opens the mail.
- **Where it works.** Inbox lines, the **File it** card in the Mac Inbox, the whole-text view you get with a long press on the iPhone, and every task row (Today, Actions and in notes).

### Before / Now
- Before: `Invoice 12 — from Anna Berg [Open the mail](message://%3Cabc@…%3E)`, all of it as text.
- Now: "Invoice 12 — from Anna Berg Open the mail", with **Open the mail** underlined in the link colour. A click or tap on it opens that very mail.
- This works for any link in a task's words, not only for mail.

### Unchanged
- The words stored in your note are not changed. Only how they look is.
- Everything else in the Inbox and in the task rows is as it was.
- Works together with AMS Mail Companion 0.20: its **PARAGON task** button (key T) now sends the same tidy line, `Subject — from Name` and **Open the mail**, so mails from that app read the same way. Before, it sent `Subject [Mail from Name: Subject](…)`.

### Signs
- **Underlined words in the link colour** in a task: a link. A click or tap opens another app, or the mail.

### Not proven yet
- Seen on the Mac test copy: Inbox, the File it card and Actions show the clean link, and a real click on **Open the mail** opened that mail in Apple Mail.
- Not seen yet: the iPhone and the iPad.

## Build 403 · 11 December 2026

**Send Mail to PARAGON: the mails you chose in Apple Mail become Inbox tasks, each with a link back to the mail (Mac only).**

### New
- **Mail › Services › Send Mail to PARAGON.** Before: from Mail you could only select some text and use Share › PARAGON. The Inbox line had no subject, no sender and no way back to the mail. Now: click one or more mails in Mail and choose **Mail › Services › Send Mail to PARAGON**. The entry shows only in Mail.
- **One open task for each mail.** The line reads `Subject — from Name` and then a link **Open the mail**. A tap on the link opens that very mail in Mail. On the iPhone and the iPad, a tap on a link to another app opens it too.
- **Three more ways in.** **File › Send Mail to PARAGON** in PARAGON. The button **Send chosen mail to Inbox** in PARAGON's menu bar window, under **Record a thought**. The link `amspara://mail`, for a Stream Deck key or a Shortcut.
- **A note says how it went.** A small note at the top right of the screen, so you see it even though PARAGON stays in the background. It is coral and stays 3 seconds: "1 mail sent to the Inbox" or "3 mails sent to the Inbox".
- **A dark red note says why nothing was sent.** It stays 10 seconds. The reasons: Mail is not open; no mail is chosen in Mail; PARAGON may not talk to Mail yet. The first time, macOS asks "PARAGON wants to control Mail": press **OK**. If you pressed Don't Allow, go to System Settings › Privacy & Security › Automation › PARAGON and switch on **Mail**.
- **Small rules for the line.** A mail with no subject reads "Mail with no subject". A subject longer than 140 letters is cut and ends with "…". Square brackets in the subject or the name become round ones, so the line stays one task and one link. A mail with no Message-ID is still filed, without the link.
- **At most 20 mails at a time.** If you chose more, the first 20 are filed and the note says how many were left out, for example "20 mails sent to the Inbox (3 left out: 20 at a time)".

### Before / Now
- Before: Share › PARAGON from Mail sent only the text you had selected.
- Now: the mail's subject, its sender and a link back, for as many mails as you chose (up to 20).
- There is no email address to forward mail to. You chose not to have one.

### Unchanged
- iPhone and iPad: Share from Mail works exactly as before.
- The Mac Share menu, the Inbox keys and every other part of PARAGON are as they were.

### Signs
- **Coral note** at the top right: the mails were sent to the Inbox.
- **Dark red note** at the top right: nothing was sent, and it says why.

### Docs
- Guide: Sharing into PARAGON (a part on mail). How it works: Sharing into PARAGON (the full detail) and Signs in this app.

### Not proven yet
- Not yet tried by hand in Mail on a Mac with real mails, and not the first-time macOS question "PARAGON wants to control Mail".

## Build 402 · 10 December 2026

**Meeting notes from long recordings, and a box for each person you share with.**

### New
- **Meeting notes (Record a Thought).** Before: a recording could run 30 minutes and every recording became a "voice note". Now: a recording of 30 minutes or longer becomes a **meeting note**. Its parts: **Summary**, **Decisions** (what was agreed), **Actions** (what someone will do), **Ideas** (only if there are any) and **Full text**. The top line reads "Meeting note · Thursday 14:00 · 45:12". A shorter recording still reads "Voice note · …". A meeting note carries the tags **voice** and **meeting**.
- **A recording may run 2 hours.** Before: 30 minutes, then it stopped and saved. Now: 2 hours. At 2 hours it stops and saves by itself.
- **The whole meeting is read.** Before: Apple's on-device model read only about the first 6,000 letters, roughly the first 5 minutes of talk, so the end of a long meeting never reached the summary. Now: it reads the whole meeting, piece by piece. This takes longer, so for a meeting the summary, decisions and actions usually come a little later. The note first shows the key points and the words "The summary is still being written. PARAGON adds it the next time it opens." Then PARAGON fills them in the next time it is open. For a long meeting it may take a few minutes: keep PARAGON open.
- **Meeting actions go to the Inbox.** Like a voice note's tasks, at most 10. The Inbox line reads "[[Title]] — meeting, 45:12" (a voice note's still reads "voice note, 0:42").
- **A box for each person (Actions › Filter › WHO).** Before: the row had one box, **Mine 12**. Now: beside it there is a box for each person who appears in your shared projects or is named on a task, for example **Anna's 4**: only the actions named for that person (`@who(Anna)`). The number is how many actions you would see. Only one box of this row can be ticked at a time: ticking **Anna's** unticks **Mine**, and the other way round. When the filter is folded, the row's words at the top say "Anna's".

- **Write it up again** on a meeting note reads the whole meeting too (it may take a few minutes), and its new actions go under **Actions**, never into a second list.
- **A recording saved after a crash** that is 30 minutes or longer is written up as a meeting as well.
- **The Voice notes list** shows a meeting note's time and length like any voice note's.
- **Several notes waiting for their summary:** the short ones are written first, the meetings last, so a long meeting never keeps a short note waiting.

### Unchanged
- Recordings shorter than 30 minutes are exactly as before: title, summary, key points, tasks, "Voice note" line.

### Already done
- The signs (ring = sync only, dot = the part's colour, orange = needs a look) came in build 393.
- The Plan page lines up (the day name starts where "Calendar" starts; the band words are 16 in) since build 393.
- Your notes live in PARAGON's own iCloud folder since 16 November.

### Docs
- How it works and the guide: Record a thought (meeting notes) and the Actions filter (the person boxes). No new sign.

### Not proven yet
- Not yet tried with a real meeting of an hour or more, and not with several people in the shared projects on a device.

## Build 401 · 10 December 2026

**Bigger icons where you asked, Mac keys in one column, and Map boxes that no longer sit on each other.**

### Changed
- **Keys in one column (Mac sidebar).** Before: ⌘1 to ⌘7 moved left or right with the width of the count beside them (⌘4 next to 21 stood further left than ⌘2 with no count). Now: the keys stand in a column of their own, one under the other, and the counts in a column of one width.
- **Today's four buttons (iPhone).** Before: the icons in One, Note, Start and Close were 17 points. Now: 22 points. The white pills are the same size as before; only the room inside them shrank.
- **Icons in the menus (iPhone, iPad).** Before: the icons in a task's long-press menu were about 13 points, and in the note's … menu 16 to 22. Now: 32 points, about four times the area. The space between the lines is Apple's own and cannot be changed.
- **Pin has a sign.** Before: Pin in the note's … menu was the one line without an icon. Now: a push pin.
- **The note's … button (iPhone).** Before: three small dots inside a ring, 22 points. Now: three big dots without the ring, 30 points. The button is the same size.
- **Gear in Browse (iPhone).** Before: 22 points. Now: 28 points.
- **Browse list icons (iPhone).** Before: a 20-point sign on a 30-point square. Now: a 26-point sign on a 32-point square, so the sign fills more of its square.

### Fixed
- **Settings search field (iPhone).** Before: build 399 put the x in a 36-point frame, which made the field taller, and the magnifier and x were still small (22). Now: both are 26 points and the field is its old height.
- **Map boxes on top of each other (Mac, iPhone).** Before: a box you had dragged to a place could land on a box the app placed itself, and their words overlapped. Now: a box the app places steps down to the next free place. Boxes you placed yourself are never moved.

### Docs
- How it works: the push pin and the three dots in "Signs in this app".

### Not proven yet
- Seen on the iPhone simulator: Today's buttons, both menus, the … button, the gear and the Browse list. Not seen: the Settings search field (Settings does not open on the simulator) and the Mac sidebar and Map — built and checked by reading the code.

## Build 400 · 10 December 2026

**Your iPhone icon wishes, and four fixes from your try-out of build 398.**

### Changed
- **Browse has its own sign (iPhone).** Before: the round button beside the tabs showed a magnifier, as if it were only search. Now: a folder with a magnifier — your places and search.
- **Bigger tab icons (iPhone).** Before: 24 points. Now: 28 points. The bar is no taller.
- **Browse list icons (iPhone).** Before: a small coloured sign beside each row (Calendar, Weekly review, Voice notes, Done, Where did it go?, Deleted, Templates, Snippets, Settings and Help…). Now: a large white sign on a square of that part's colour, as in Apple's Settings. The rows are no taller.

### Fixed
- **Return while renaming an Inbox line saves (Mac).** Before: Return put the old words back, because Return also meant "start renaming". Now: Return saves the new words. Clicking somewhere else saves too; Escape keeps the old words.
- **Command-J opens Settings parts (Mac).** Before: typing "sync" and pressing Return on a Setting row did nothing. Now: the Settings window opens showing that part.
- **Back reaches the Map (Mac).** Before: the Map opens in its own window, so Back (Control-Command-Left Arrow) skipped it. Now: Back goes to the Map, then to the screen before it.

### Docs
- How it works: the Browse sign and the coloured squares in "Signs in this app".

### Not proven yet
- Seen on the iPhone simulator: Browse list and the Browse sign. The three Mac fixes are built and checked by reading the code, not yet pressed on a Mac. Not yet on your own devices.

## Build 399 · 10 December 2026

**Bigger icons in buttons on the iPhone and iPad. The buttons stay the same size.**

### Changed
- **Top-bar icons (iPhone, iPad).** Before: the icons in the round buttons at the top were 16 points, small inside their circle (the note's **…**, Zoom out, Zoom in, Arrange, Share and New on the Map, the gear, Back, Forward, Close note, Find in note). Now: 22 points. The buttons are as big as before. The Mac keeps its size.
- **The clear button (x) in Settings' search field.** Before: about 11 points, very hard to see and hit. Now: 22 points, with a 36-point touch area. The magnifier in the field is bigger too.
- **Other buttons that are only an icon.** Before: 10 to 16 points. Now: 22 points on the iPhone and iPad: the Inbox bin, the x that removes a line or a chip when capturing, the timer on a task, the info button in a note, the Plan page's arrows, its … and Calendar blocks, and the Weekly review's week arrows. The fold arrows on Inbox Notes and Actions groups: 16 points (were 12).
- **The "open in Calendar" arrow on a calendar row (Today).** Before: 12 points in its round button. Now: 17 points, same round button.

### Not proven yet
- Seen on the iPhone simulator: the Today screen and Browse. Settings could not be opened on the simulator (its location service hung). Not yet seen on your own iPhone and iPad.

## Build 398 · 10 December 2026

**Rename an Inbox line with one key, and from the File it title.**

### New
- **R or Return renames the picked Inbox line (Mac, and iPad with a keyboard).** Before: Rename… was only on the line's right-click menu. Now: pick a line, press **R** or **Return**, and its words open for typing. Return saves the new words, Escape keeps the old ones. The line stays picked.

### Fixed
- **Right-clicking the big title in the File it column opens a menu (Mac).** Before: nothing happened, no menu at all. Now: a menu with **Rename…** on top (it opens the line's words on the left for typing), then the line's usual menu: Move to, Turn into a note, Block time, Remove the date, Snooze, Delete.
- **Escape while renaming keeps the old words.** Before: Escape did nothing in the rename field.

### Docs
- How it works, Sorting the Inbox, says how to rename.

### Not proven yet
- Not yet seen on your own Mac and iPad.

## Build 397 · 9 December 2026

**The All keys window now fits an iPhone and an upright iPad.**

### Fixed
- **All keys fits the screen (iPhone, iPad).** Before: on an iPhone the window was cut off on the left and right, and the one column and the Done button could not be seen whole; build 394 had fixed only the upright iPad. Now: on an iPhone the cards stand in one column that scrolls when it is tall, and Done is whole. On a wide iPad they stand in two columns as before. The Mac window is unchanged.

### Docs
- How it works, the All keys part, names the shared keys page 1.1.3.

### Not proven yet
- Not yet seen on your own iPhone, iPad and Mac.

## Build 396 · 8 December 2026

**The + is also gone from the top of Done, Deleted and Recent; four screen tests that checked old screen titles are fixed.**

### Changed
- **No + at the top of Done, Deleted and Recent (iPhone, iPad, Mac).** Before: build 395 took the **+** (New) button away from **Where did it go?** and the Weekly review only; Done, Deleted and Recent still had it. Now: all five screens have no **+**. Why: there it opened the general **New note** sheet, so the note went to the Inbox and added nothing to the list you were looking at. **Command-N** and the round **+** on the iPhone tabs still make a new note from anywhere.

### Fixed
- **Four screen tests that checked old screen titles.** Before: they looked for titles the screens no longer have and failed. Now: they check the current titles. Nothing changes in the app.

### Not proven yet
- Not yet seen on your own iPhone, iPad and Mac.

## Build 395 · 8 December 2026

**Weekly review and Done are indigo, no teal any more; the useless + is gone from the top of Where did it go? and the Weekly review; Back keeps Forward after a note was filed.**

### Changed
- **Weekly review, Done and the Look back group are indigo.** Before: teal (day #1E7F84, night #5FC2C7), which broke your rule of no teal. Now: indigo (day #4451B8, night #9AA6F2). It is the same colour everywhere these parts show: the band, the main button, the chips on the review strip, the sidebar group **Look back** on the Mac and iPad, the Command-7 row and the chosen row. You saw four choices in one picture (indigo, crimson, tangerine, wine). You first took tangerine, then indigo once we told you tangerine was nearly the orange that means only "needs a look" (#D4640A by day, #FFA23A at night).
- **The Now colour stays.** Slate blue (#4B7F9E) for the Siri and Search tile and the Now line is a grey-blue, not teal, so it was not changed.
- **The + at the top of Where did it go? and of the Weekly review is gone (iPhone, iPad, Mac).** Before: a **+** (New) button sat in the top bar of both screens. It opened the general **New note** sheet, so the note went to the Inbox and added nothing to those screens. Now: no button there. **Command-N** and the round **+** on the iPhone tabs still make a new note from anywhere.

### Fixed
- **Back to a filed Inbox note keeps Forward.** Before: if you went Back to an Inbox note that had been filed in the meantime, the Forward steps were lost. Now: Back still lands where it can and Forward stays.

### Docs
- How it works, the guide and the colour table now say indigo for Weekly review, Done and Look back. The guide has a new picture line for the Weekly review (pictures by day and night are made separately) and a **Signs in this app** part with the colours.

### Not proven yet
- Not yet seen on your own iPhone, iPad and Mac.

## Build 394 · 8 December 2026

**Fixes from the try-out of build 393: the start line stays, Someday has its own place and mark, the Map box stays chosen, the review strip names the step, Jump is on the J key and finds Settings, Put back says where, Back works with a note open, and All keys fits the iPad and iPhone.**

### Changed
- **The start-screen line stays (pick 25).** Before: **New in build 393 — tap to read** went by itself after 3 starts, so you could miss it. Now: the line (**New in build 394 — tap to read**) stays until you tap it. It still never shows on a first install.
- **Someday in the task menu (iPhone, iPad, Mac).** Before: **Someday** sat at the foot of **What kind** and had the same hourglass as **How long**. Now: it is in the **When** group, the second line right after **Reschedule**, with the pause mark (the same mark as a project that is On hold). **Not someday any more** is in the same place. On **Where did it go?** a Someday row has the pause mark too.
- **Show on the Map (pick 6).** Before: on the iPhone the Map could open so small that the box was hard to see, and after a zoom or a scroll you could not tell which box it was. Now: the Map opens at full size (100 %) at least, and the box stays chosen as if you had tapped it: its links lit, the rest pale, its name and what it serves in the line at the foot. The short glow stays.
- **Jump on the Mac (pick 1).** Before: the key was **Command-K**. Now: **Command-J** (your choice). **Command-K** now opens **All keys**, as in your other apps; **Shift-Command-?** still opens it too. The **All keys** list says ⌘J for **Jump to…** and ⌘K for **All Keys**.
- **Jump on the iPhone (pick 1).** Before: a plain field with no help. Now: the field is a filled grey rounded box like a search field, and one line under it says: "Type a name: a screen (Today), a note, or a part of Settings (sync). Or tap a row below."
- **Jump finds Settings (pick 1).** Before: Jump found screens and notes only. Now: it also finds the parts of Settings, up to 3 rows with the grey word "Setting" (type "sync" and you get **Reminders sync**). Choose one and Settings opens with that name in its search field, so only that part shows.
- **Weekly review strip (pick 18).** Before: the strip said "Step 3 of 10" and had the ten squares. Now: two lines, "Step 3 of 10" and under it the step's name (for example **Empty the inbox**), then the row of squares.

### Fixed
- **Weekly review strip after a press (pick 18).** Before: after you pressed a step square, the strip could show one step too low, and on the iPhone a press on a square sometimes did not reach it at all. Now: the step you pressed opens and stays named until you scroll yourself, and the squares are bigger on the iPhone (28 points, were 22) in a plain row.
- **Put back on Done, Dropped and Someday (pick 24).** Before: the row just left the list and you did not see where the task went. Now: a message names the note it is open again in ("“Buy rope” is open again in “Plan the Kungsleden trip”") with a **Show** button that opens that note. The row still leaves the list. The page's foot says so too. (Put back on Archive and Deleted already opened the note.)
- **Back and Forward through screens (pick 10).** Before: on the Mac and iPad a change of screen counted only when no note was open, and on the Mac a note usually stays open, so ⌃⌘← did nothing. Now: it works also with a note open beside the list. A place is now the screen plus the note open on it.
- **All keys page.** Before: it was held 680 points wide, so on an upright iPad beside the sidebar and on the iPhone it was cut. Now: it uses the shared keys page 1.1.2: it fits the iPad and the iPhone (one column, scrolls, **Done** whole).

### New
- **Pictures in How it works.** Before: How it works was words only. Now: the parts changed in this build have a picture of the real iPhone screen, by day or by night as your device is set: the task menu, the Weekly review strip, the Jump page, Show on the Map and Put back. Press a picture to see it bigger; **Done** closes it.

### Not changed
- Settings switch **Show Work** (pick 14) and the plain circle signs (pick 19): you said "not now".

### Not proven yet
- Seen on the iPhone simulator by day and by night (all six fixes) and on the Mac (Back with a note open, the strip with step names, How it works pictures, by day and night). Not yet seen on your own iPhone, iPad and Mac; the start-screen line after an update cannot be shown on a test copy.

## Build 393 · 8 December 2026

**25 picks for finding your way: a jump field, paths under every note, one name for each screen, and clearer marks and menus.**

### Getting there faster
- **A jump field (Mac and iPad).** Before: you reached a screen or a note through the sidebar or Search. Now: **Command-K** (or **Go › Jump to…**) opens a small panel, **Jump to a screen or a note**. It shows up to 8 rows, each with the part's mark, its name and a grey kind word ("Project", "Goal", "Screen"). The last row searches all your notes. Up and Down arrows move, Return goes, Escape closes. With nothing typed it lists the 5 notes you opened last. The key is also in **All keys**, card **Find**.
- **A round search button (iPhone).** Before: 5 tabs, the last one **Browse** with a folder. Now: 4 tabs (Today, Plan, Actions, Inbox) and a round search button beside them, on every tab. The button is **Browse**: it opens the same Browse screen the folder tab did. The field at the top of Browse reads **Search or jump to…** (before: **Search notes**) and opens the jump page with the cursor in the field: type a screen or a note and go there. Its last row, **Search all notes**, opens **Search** as before. From any tab the jump field is 2 taps away.
- **Show on the Map.** Before: you found a note's box on the Map by looking. Now: **Show on the Map** is in the iPhone note's **…** menu, in the menu of rows (note list, **Projects**, **Areas**, **Goals**, **Aspirations**) and in **Go** on the Mac and iPad. The Map scrolls the box to the middle and lights it softly for about 2 seconds. Daily notes and Work have no box, so no button.
- **Back and Forward through screens (Mac and iPad).** Before: **⌃⌘Left Arrow** and **Right Arrow** went back and forward only between notes. Now a change of screen (Today, Map, Search, Weekly review…) counts as a step too. The Work screen never does.
- **Pinned notes.** Before: no way to keep a note close. Now: **Pin** and **Unpin** (words, no mark) in the note's menu, the note toolbar on the Mac and iPad, and the menu of note rows. Up to 5, A to Z; the sixth says "5 notes are pinned. Unpin one first." They show as a group **Pinned** above **Do** in the sidebar (only when one is pinned), and under the search field in **Browse** on the iPhone. The pin follows to every device. Notes in Work cannot be pinned.
- **Settings search and tiles.** Before: Settings was one long list. Now: it opens with **Search settings** and 14 equal coloured tiles (15 with **Health** on iPhone and iPad). A press on a tile scrolls to that block. Typing keeps the blocks with every word; none says "No setting with these words."
- **A task menu in groups.** Before: one long menu of 24 entries. Now: **Focus on this**, then 4 headed groups, **When**, **Who and where**, **What kind** and **Move and change**. Still 24 entries; nothing is lost. The Inbox line menu is unchanged.
- **Messages with Show.** Before: a message offered only **Undo**. Now a second button, **Show**, takes you to where the thing went, and the message stays 6 seconds. "Put aside for someday." opens **Actions**; "Moved to X" the note; "X deleted." **Deleted**; "Added to…" and "Time block updated" **Plan**; the voice messages Inbox, Resources or **Voice notes**. New: "X archived." (before, no message), with **Show** to the Archive. "X is back", saved templates, tags and sync messages have no **Show**.
- **Doors on the start screen.** Before: any tap went in. Now: the line with what is due goes to **Today**, the **Inbox** line goes to the **Inbox**; each ends with a small chevron. A tap anywhere else still goes in.
- **A news line.** After an update, one coral line, **New in build 393 — tap to read**, shows under the two waiting lines and opens **What's new**. It is gone after one press, goes by itself after 3 starts, and never shows on a first install.

### Knowing where you are
- **A path line under a note's title.** Before: a plain "Serves <goal>" fact. Now: a line like "Healthy body › Kungsleden 2027 › Buy boots". Each name above the note is a button in its colour that opens that note. It goes up through goal, area and the area's parent, at most 4 names, and scrolls sideways when long. A note that serves nothing has no line. The **Serves…** button stays.
- **Details.** Before: the fold above a note's text read "Settings block hidden". Now it reads **Details**.
- **Today's band line.** Before: nothing under the date. Now: "3 due today · 2 overdue", each part a button with a faint underline that opens its section and scrolls to it. A part with 0 is left out; not shown while you pick. The band is one row taller. iPhone, iPad and Mac.
- **A swipe hint (iPhone, iPad).** Before: no hint. Now: under the first task on Today, one faint line, "Swipe right: done · swipe left: tomorrow". It goes once each swipe has been used 3 times on this device.
- **Grey keys in the Mac sidebar.** Before: no key shown. Now **⌘1** to **⌘7** show faint grey before the count on the 7 rows, white at 65 % on the chosen row; they give way when the name would be cut.
- **About This Screen.** Before: Help opened the whole guide. Now: Mac **Help › About This Screen**, iPad keyboard **Help › About this screen**, and on the iPhone and iPad a first row **About <screen>** in the contents of **How it works**. Each opens the part for the screen you are on.
- **Step strip in the Weekly review.** Before: you scrolled through 10 steps. Now: "Step N of 10" and 10 numbered chips on one line (sideways scroll on the iPhone). A press opens that step. A filled chip means nothing is left to do (steps 3, 8, 9 and 10 never fill); the bold figure is where you are.
- **One left edge.** Before: band words started 20 points in. Now 16, like page titles, on iPhone, iPad and Mac. In **Plan** the day header starts 42 points in (before, 12), where the lanes' words start.
- **Where did it go?** Before: each way of putting a thing away had its own place and its own way back (Done, Someday, Dropped, Archive, Deleted), and an archived note had no way back at all. Now: a list of the last 20 things put away on this device since this build, newest first, each with a grey line ("Done · today 14:20 · in Car") and **Put back**. A press on a row opens where it is now. Empty: "Nothing put away on this device yet." Each device has its own list (at most 50 remembered); widgets and other devices do not add to it. New: a note you archive from now on can be taken out of the Archive again with **Put back** on this page, back to its old place. Notes already in the Archive stay as they were. **Put back** is not offered where it is not certain which line is meant (two lines with the same words) or for a repeating task that has already made its next line. Nothing from a Work note is listed.

### One name, one place
- **Actions.** Before: **All actions** on the Mac and iPad, **Actions** on the iPhone. Now: **Actions** everywhere, also in the messages ("Find it in Actions under Someday") and **All keys** (⌘4 **Actions**; ⌘3 reads **Plan**, before "Time Blocks"). Kept: the lane **Time blocks** inside **Plan**, "1 time block today" and Settings **Time blocks go to**.
- **Sidebar groups (Mac, iPad).** Before: 4 groups, **Do**, **Goals and PARA**, **Look back**, **Tools**. Now: 5, **Do**, **Goals and PARA**, **Find** (**Tags**, **Map**, **Recent**; **Search** on the iPad), **Look back** (**Calendar**, **Weekly review**, **Voice notes**, **Done**, **Where did it go?**, **Deleted**) and **Tools** (**Templates**, **Snippets**).
- **Browse on the iPhone.** Before: groups **Goals and PARA**, **Plan** and others. Now: **Goals and PARA**, **Find** (**Tags**, **Map**), **Look back** (was **Plan**) and **Tools**. **Goals and PARA** is 2 rows of 3 equal coloured tiles with a large white mark, name and count; **Find**, **Look back** and **Tools** stay rows.
- **Show Work.** Before: the Work row appeared only after a hidden long press. Now: **Settings › Notes folder** has a switch **Show Work**. Off hides only the row; no note is touched; on shows the row without jumping to Work. Work stays apart: its notes stay out of Today, the Map, search and Reminders. The long presses stay. The switch is greyed while no notes folder is open.

### Clearer screens
- **Signs: one meaning each.** A ring means sync only, a dot a part's colour only, orange needs a look only. Changed to fit: the **One** button on Today and the page **One thing** is the figure 1 alone (before, a ring with a 1); the chosen icon on a note's **Icon…** chip sits on a soft filled square in the note's colour (before, a 1-point ring); a project with no icon shows the project flag in its status colour (before, an 8-point dot); **Tasks cancelled in notes** in the sync report is grey (before, orange); the **!** of an important task in the editor is the part's colour, bold (before, orange).
- **Left as it is.** The task's own tick circle, and the plain circle for "N open" counts, status **Active**, "not chosen" in pick lists and **Plan** time cards (about 10 screens). The Settings gear keeps its amber **!** badge.
- **Equal tiles.** The Settings tiles and the **Goals and PARA** tiles are the same size in each set, in full colour.
- **How it works, Every detail, Words and Look** are updated for all of this.

### Not proven yet
- Not yet seen on a real iPhone.

## Build 392 · 7 December 2026

**The sync menu in the Mac menu bar has the same order as the sidebar panel and the iPad, and its ring is drawn with a much thinner line.**

### Changed (Mac)
- **Before (builds 303–391):** the menu under the coral sync ring in the menu bar listed the sync line, then **Sync now**, **Show me what would change…**, **Last sync report…**, a line, **Sync settings…** and **Show PARAGON**.
- **Now:** the sync line, a line, **Sync settings…**, a line, **Last sync report…** (only after a sync), **Show me what would change…**, **Sync now** with its key **⇧⌘R** shown on the right, a line, and **Show PARAGON**. The same order as the panel at the foot of the sidebar (build 391) and the iPad's menu.
- **A thinner ring in the menu bar** (his word: "far too noticeable"). Before: the coral ring was drawn with a 2.2-point line. Now: 1.1 points, half as thick; size (16 points) and colour unchanged. The ring at the foot of the sidebar and on the iPhone and iPad keeps its 2.2-point line.

### Not proven yet
- Not seen on screen: the menu bar menu itself and the thinner ring (the test copy's menu bar icon could not be captured).

## Build 391 · 7 December 2026

**The sync ring's panel on the Mac now looks and orders like the iPad's.**

### Changed (Mac)
- **Same panel as the iPad.** Before (builds 312-390): a click on the sync ring at the foot of the sidebar opened a small plain list: **Sync now**, **Show me what would change...**, **Last sync report...**, a line, **Sync settings...**. The rows were small text with 5 points above and below, and nothing lit up under the pointer. Now: **Sync settings...** is on top, a line under it, then **Last sync report...** (only after a sync), **Show me what would change...**, and **Sync now** at the bottom, nearest the ring the panel rises from.
- **Roomier rows.** The text is the normal body size and each row has 7 points above and below (before: 5). A soft rounded highlight follows the pointer. The panel is 260 points wide.
- **The key is shown.** **Sync now** shows its key, ⇧⌘R, on the right. The key is not new: ⇧⌘R has synced at once since earlier builds, on the Mac and on the iPad with a keyboard (menu **PARAGON › Sync with Reminders**).
- **Same as before.** What each choice does, and the iPad and iPhone, are unchanged.

### Not proven yet
- A real click on his Mac.

## Build 390 · 7 December 2026

**The capture key from any app now starts dictating at once (Mac).**

### Changed (Mac)
- **Dictate starts by itself with the capture key.** Before (builds 315–389): the key opened the small capture panel, and to dictate you had to click **Dictate** (the microphone). Now: the key opens the panel and starts dictating at once. **Dictate** is already on (it reads **Stop**, filled) and your words appear in the field as you speak. Return (Save) saves, **Stop** ends listening, Escape or the key again closes without saving. If you start typing while it listens, listening stops by itself, so your typing is not overwritten.
- **Only the key does this.** Opening quick capture from the menu bar tray, with Shift-Command-N, or on iPhone and iPad is unchanged: **Dictate** stays off until you press it.
- **Same as before.** The language is the one in **Settings › Voice**, recognition stays on the device, and if microphone or speech permission is missing the red line under **Dictate** says so.

### Not proven yet
- NOT seen: a real ⌃⌥Space press with a real voice on your Mac.

## Build 389 · 7 December 2026

**PARAGON's two Mac menu bar icons can be told apart by AMS Tidy Bar, and PARAGON coral is a touch pinker.**

### Changed
- **PARAGON coral, a new shade.** Before (builds 387–388): #F2523F by day, #FF7A6E at night, #FF5A4F in the menu bar. It sat close to the morning coral of **Start** (#C8553D by day, #F08A74 at night). Now: #F24A58 by day, #FF7684 at night, #FF5663 in the menu bar. It is still coral, a touch pinker and brighter, so the two cannot be mixed up. The morning coral is unchanged.

### New (Mac)
- **Hidden names for the two menu bar icons.** Before: macOS knew both only as "Item-0" and "Item-1", the same names many other apps' icons have, so AMS Tidy Bar could not say which icon was PARAGON's. Now: the tray is "paragonCapture" and the ring is "paragonSync". **Nothing of this shows in the menu bar**: no word is drawn, both icons stay about 20 points wide. The place each icon had is kept.

### Not proven yet
- Seen on a test copy: both names are given, each to the right icon. NOT seen: that your real icons keep their place after the update, and Tidy Bar listing them (Tidy Bar itself is not changed in this build).

## Build 388 · 7 December 2026

**The coloured sidebar no longer cuts "Weekly review" short.**

### Fixed (Mac and iPad)
- **Before (build 387):** with the new tiles and count pills, "Weekly review" showed as "Weekly revi…" at the usual sidebar width (seen on the real Mac). **Now:** tile 20 points (was 22), gap 6 (was 8), pill padding 5 (was 7), and the sidebar is 215 points wide to begin with (was 200) and 190 at least (was 180). The words stay on one line.

### Not proven yet
- NOT seen at night, and not seen on an iPad.

## Build 387 · 7 December 2026

**PARAGON's two Mac menu bar icons lost their words, PARAGON has its own colour (coral), and the sidebar has much more colour.**

### Changed (Mac)
- **Menu bar.** Before: the quick-capture tray showed "PARAGON quick capture" beside it (181 points wide) and the sync ring showed its time and the number of tasks due today, for example "3 · 11:20" (124 points wide). Together they pushed your other icons out of the bar. Now: each is the icon alone, about 20 points wide (together about 40 points, before about 305). The words are still in the ring's right-click menu and in the VoiceOver label.
- **The ring's colour.** Before: green under an hour, yellow after that, grey before any sync. Now: PARAGON coral always, and only a sync with conflicts is red. The fill still shows the time since the last sync and empties over 2 hours. The tray is coral too.

### New: PARAGON coral
- **One new colour, `Theme.signature`.** By day #F2523F, at night #FF7A6E. The two menu bar pictures use #FF5A4F, because a picture cannot follow day and night.
- **What it is.** The colour of PARAGON itself. It belongs to no part, it is not "needs a look" (orange stays that) and it is not the morning coral of **Start** (#C8553D by day, #F08A74 at night; unchanged).
- **Where it shows.** The two Mac menu bar icons; the start screen (a short coral line under the name PARAGON, and the weekday line in coral); the empty **Inbox** (the tray mark is coral; before, leaf green); the **Version** line in **Settings › About**. Nowhere else.
- **The rule.** Coral means PARAGON itself is speaking.
- **Chosen by you on 7 December 2026** from four: coral, pink, sky blue and sunshine.

### New: a colourful sidebar (Mac and iPad, his pick C of 7 December 2026)
- **Before:** coloured icons on plain rows, grey group headings, grey counts, the chosen row filled in its part's colour.
- **Now:** each group has a colour: **Do** is PARAGON coral, **Goals and PARA** gold, **Look back** teal, **Tools** grey. The group's heading is in it and its rows lie on a very soft panel of it (7 % strength). Each icon sits on a small tile of its part's colour (16 %). Each count is a pill in its part's colour. The chosen row keeps its deep fill and white words and gets a short white strip at its left edge.
- The sidebar now never uses grey for a count; the group colours are not signs of a part (the part's colour stays on its tile).

### Words
- **How it works** has a new short text, **The colour of PARAGON**, and **Signs in this app** has the new entry **PARAGON coral**. The sync ring entries say the Mac ring is coral. **Look** has the coral row. The **Guide** and the spec lines about the menu bar are updated.

### Not proven yet
- NOT seen on your real menu bar yet: the two icons at about 20 points, their look beside your other icons, and coral against a light and a dark menu bar. The coral screens were not seen at night on a real Mac.

## Build 386 · 4 December 2026

**Record a Thought: Swedish works on an iPhone that lacks Apple's Swedish speech model, a recording is never lost, and the recording page moves smoothly.**

### Fixed and changed (iPhone and iPad)
- **Swedish.** Before: on the iPhone, Apple's speech model did not offer Swedish ("Languages: English ready · Swedish missing" in Settings › Voice), so Swedish could not be recorded. Now: Swedish is recorded with Apple's dictation model instead. **Get ready** fetches it, **Settings › Voice** counts it as ready, and kept sounds in Swedish are written up the same way. English is unchanged. The press log (**What the last presses did**) says "Dictation model: using sv-SE".
- **A recording is never lost.** Before: the sound was saved to a file while you recorded, but the file was listed only at Stop. If iOS closed PARAGON or it crashed mid-recording, the file was left behind and never found. Now: at the next start PARAGON looks for such files (at least 2 minutes old and at least 2 seconds long), writes up the words and files them like a kept sound. A flash says **A recording from earlier is now in the Inbox**. A file shorter than 2 seconds is thrown away.
- **Smoother.** Before: the recording page cut in and out. Now: it eases in and out (a fade and a tiny scale). The sorted cards slide in from the top and slide out when you skip one. With **Reduce Motion** on, the movement is left out.

### Not proven yet
- NOT tried on a real iPhone: the Swedish dictation model, the recovery of an orphaned recording, a press while the phone is locked, and a press while PARAGON is closed.
- A locked iPhone asks for Face ID before an action that opens an app runs. That is an iOS rule and is expected; it is untested here.

### Words
- **How it works**, the **Guide** and the spec have the language line and the Record a thought text updated. **Signs in this app** needs nothing.

## Build 385 · 4 December 2026

**On the iPhone, Today gets the same top line, the Inbox loses its capture field, Actions folds by project, and the tab bar gets out of the way.**

### New (iPhone)
- **Actions folds by project.** Each project's group in **Actions** now folds by a tap on its heading. A chevron on the heading shows the state: **up** = open, **down** = folded. PARAGON remembers which groups you folded, between visits. Before: every group was always open and you scrolled past it. The **Open** button on the heading stays. Example: fold "Garden shed" and its 6 tasks are gone from the list until you tap the heading again.
- **The tab bar shrinks while you scroll.** When a list scrolls down, the floating tab bar at the foot shrinks to a small bar; when it scrolls up, it comes back. This needs iOS 26 or newer (older iPhones keep the bar as it was). About 80 points more of the list is visible while you scroll down.

### Changed (iPhone)
- **Today: the top line.** Before: a small title in the middle of the bar, a big title under it, then Today's coloured band. Now: the heading **Today** stands on the left of the top line, in the part's colour, with no count, and the sync mark is on the right. The centred bar title and the big title are gone. Today keeps its own coloured band with the date and the three round buttons (today's note, **Start**, **Close the day**). It is the same top line as Inbox, Plan and Actions. It saves about one row.
- **Inbox: no capture field.** Before: the field **Capture something...** and a line under it sat at the top. Now: neither is drawn. A new line comes from the round **+** above the tabs: it opens **New** with **Inbox** chosen, where you capture as before (chips, Dictate, Scan a list). The list starts one row higher. When the Inbox is empty, the button **Capture something...** is still there and still works.
- **Not changed, on purpose.** **Done** (its day card is already its heading) and **Recent** (one flat list) have no folding.
- The iPad and the Mac are unchanged: the Inbox keeps its capture field there, and the tab bar and group headings are as before.

### Words
- **How it works** and the **Guide** have the Inbox capture field, Today's top line, the tab bar and the folding in **Actions** updated, and **Signs in this app** has the chevron on an Actions heading. The pictures of Today, Inbox and Actions need new pictures (day and night).

## Build 384 · 4 December 2026

**On the iPhone, Plan and Actions get the same top line as the Inbox.**

### Changed (iPhone)
- **Plan and Actions: the top line.** Before: a small title in the middle of the bar, a big title below it, and a coloured band under that with a line such as "3 open". Now: the heading (**Plan** or **Actions**) stands on the left of the top line in the part's colour, with a small count capsule beside it, and the sync mark is on the right. The centred bar title and the coloured band are gone, so the list starts one band higher. It is the same top line the Inbox got in build 383.
- **The count.** **Plan**: the number of blocks in today's plan. **Actions**: the number of open actions. It is the same number the band said before ("3 open" is now a capsule with 3).
- **Screens opened from Browse** (Goals, Projects, Calendar, Weekly review, and Inbox, Plan or Actions when opened from there) are unchanged: their own title and the coloured band with the count. Only the three tabs have the new top line.
- The Mac and the iPad are unchanged.

### Words
- **How it works** has the top line of Plan and Actions updated. The picture of Plan and Actions needs a new picture (day and night).

## Build 383 · 4 December 2026

**The iPhone Inbox is calmer: its Notes part folds, the bin is easier to hit, and the sync mark has no word under it.**

### New (iPhone)
- **Notes folds.** The **Notes** heading band in the Inbox now has a chevron. Press the band to fold the part away or open it; PARAGON remembers your choice. Before: the whole list of notes was always open. Now: open, it shows the 3 newest notes, and a row under them says **Show all 12** (for 12 notes). **Show all 12** opens the rest, and the row then says **Show fewer**, which goes back to 3. With 3 notes or fewer there is no such row.

### Changed (iPhone)
- **The bin on a note is easier to hit.** Before: a small bin, about 24 points wide. Now: the tap area is at least 44 points wide. It is still only the icon, with no word. Spoken by VoiceOver, it says **Remove** (before: "Delete"). It still removes the note, and **Undo** is in the message.
- **The top line.** Before: the **Inbox** heading had its own row, the sync mark sat on a row of its own above it, and a green band said "N waiting". Now: **Inbox** and the sync mark share the top line, and the whole top is moved up by one row. The green "N waiting" band is gone; the count sits right beside the heading ("Inbox 7"). Nothing else on the screen moved.
- **The sync mark has no word under it, on every iPhone tab.** Before: a small word sat under the ring ("Synced just now", "10:05", "Yesterday", "Not yet"). Now: the ring alone says it, by colour. **Green** ring: synced within the last hour. **Yellow**: the last sync is older than an hour, or it waits for iCloud. **Orange**: never synced. **Red**: the last sync had conflicts. Before, a never-synced ring was grey and empty; now it is orange. Press still syncs, press and hold still has the menu, and the menu shows the sync line in words ("Synced at 10:55"). The Mac and the iPad are unchanged.
- **Stronger Inbox colour.** The **Notes** heading band and the note rows carry more of the Inbox's leaf green: the band is a deeper green with white words, and each note row has a green tint and a green dot at the left. Before: both were pale.

### Words
- **How it works** has the Inbox part updated (the fold, the bin, the top line). **Signs in this app** has the chevron on a heading band, and the sync ring's four colours.

## Build 382 · 3 December 2026

**The key for All keys now works on the Mac.**

### Fixed
- On the Mac, ⇧⌘? did nothing in build 381: macOS keeps that key for its own "open the Help menu", before PARAGON's menu item hears it. Now PARAGON catches the key itself. ⇧⌘? opens the All keys window; pressed again it closes it. **Help › All Keys** and **Settings › Help › All keys** work as before.
- The list names the key as ⇧⌘? (it said ⌘?).

### Changed
- The All keys window is the same in every AMS app: the cursor starts in the search field, **Tab** goes to **Help** (here there is no Open Settings), **Return** or **Escape** closes it. On the Mac the buttons can now be reached with Tab even when "Full keyboard access" is off.
- Shared window package: version 1.1.0.

## Build 381 · 3 December 2026

**Record a Thought: the page after Stop is easier to work with, and there is a new window with all keys.** (From his screen recording of 3 December.)

### New (iPhone and iPad)
- Each card on the page after **Stop** has a small **Skip** beside **Create**. The card folds to one line, "Skipped", with **Undo**.
- A skipped card is left out of **Create all**.
- A task that is already in the Inbox leaves it when the page closes.
- A made card is one line with **Created** and **Open**. **Open** opens the task's note (Inbox or today's note), the meeting in Calendar, or the new note.
- Small remarks about the day ("Slept 2 hours extra") become a **Note** for **Today's note**. It is one line in today's daily note, not a note of its own in Resources. The card says "Today's note".
- The summary and the key points fold to one line, "Show the summary and key points", so the cards get the page.

### New (iPhone, iPad and Mac)
- **All keys**: the same keys window as in Seedboard and the other apps, with the keys in small topic cards.
- Open it with ⌘? or in Settings › Help › **All keys**.
- **Help** in that window opens How it works.
- Before, ⌘? opened How it works. Now How it works has no key of its own.

### Changed
- One sentence that names two things to do now becomes two actions. Before: one action. Now: "Pick out the garbage" and "Make the laundry".
- The boxes and buttons on the page have smaller corners.

### Fixed
- "Note created." and other short messages stayed on screen for over a minute and followed you to other screens. Now they go after about 2 seconds, always.
- "Recording. Press again to stop." no longer covers **Mark** and **Pause**.
- **Get ready** fetched only English. Now it fetches English and Swedish, one after the other.
- When one is missing, **Get ready** says "Not ready yet: … is missing". Before, it said "Ready".
- The press log lists each step of **Get ready**.

### Not there
- **Skip** and **Open** are not on the Mac card.
- PARAGON cannot tell English from Swedish by itself.

## Build 380 · 3 December 2026

**Safety compares a suspected copy with its original and says what it found.** (iPhone, iPad and Mac.)

### New
- Under each suspected copy one sentence: "Exactly the same words as the original. Safe to remove.", or "Different words from the original (N against M bytes). The copy is the newer one. Compare them before you remove anything.", or "The original is not there any more", or "Not compared".
- The fix steps fit what was found: 3 short steps when every copy is identical, 5 when one differs.
- The line says "may be a copy" instead of "is a conflict copy".
- The app's own "(conflict …)" copies are compared with their original too.

## Build 379 · 3 December 2026

**Safety no longer calls two different notes a conflict.** (iPhone, iPad and Mac.)

### Fixed
- Before, "Recording Number One" beside "Recording number one 2" was shown as a conflict copy. They are two different notes whose names differ only in capital letters; the Mac cannot keep both under one name, so PARAGON numbers the second. Now a note counts as a conflict copy only when its twin is spelled exactly the same.
- **Show the notes folder in Finder** opens the folder itself. Before, it opened iCloud Drive and marked a wrong folder.

## Build 378 · 3 December 2026

**Safety tells you how to fix each problem.** (Builds 376 and 377 went to TestFlight by mistake without these changes; 378 is the first that has them.)

### New
- On the **Conflict copies** line a button, **Show the notes folder in Finder** (in Files on the iPhone and iPad), opens the notes folder at once. Before, you had to find it in Settings first.
- **How it works** has a new part, "If a line is amber", with the fix steps for all four kinds of Safety line.

- **Conflict copies:** the names of the copies are shown at once, and 5 steps say what a conflict copy is, how to find it (Settings › Notes folder › Show in Finder), how to keep what you want and remove the copy.
- **Devices on different builds:** 3 steps (update in TestFlight, open PARAGON once, look again).
- **Old or missing copies:** 3 steps (leave PARAGON open for a minute, check the notes folder).
- **Sync conflicts:** 3 steps (check the task in PARAGON and in Reminders, fix it, sync again).
- Lines that are fine show no steps.

## Build 375 · 2 December 2026

**Record a Thought, checked once more before you try it.** (iPhone and iPad.) A second reviewer read every change of today and found eight weak spots. All are fixed:

### Fixed
- A press puts away a waiting check card first, so no card covers the recording page. No check card opens while a recording starts or runs.
- Opened by the press, PARAGON waits up to 3 seconds to come to the front before it asks for anything, so the microphone question can show when it must.
- A task you change to **Meeting** or **Note** leaves the Inbox only once the meeting or the note really exists. If the calendar says no, the task stays.
- Meetings and notes from one recording can never show up on the page of the next one.
- The better English speech model is fetched only after **Stop**, never while you speak, and the language in use is never let go to make room.
- Two different tasks such as "Call Anna" and "Call Anna about the budget" both get a card.
- Kept sounds are written up one at a time, and never during a recording.
- A recording that could not start leaves no sound file behind.

## Build 374 · 2 December 2026

**What you say is never lost.** (iPhone, iPad and Mac.)

### New
- While you record, PARAGON also keeps the sound itself, in its own folder on the device.
- If Apple's speech-to-text cannot start (a missing speech model, a busy iPhone), the recording goes on. The page says "Recording. Your words are written after Stop."
- After **Stop**, PARAGON writes your words from the kept sound and files them as usual.
- If that cannot be done right then, the sound waits. The next time PARAGON opens, it writes the words and files the thought, with its own time, and says "A recording from earlier is now in the Inbox".
- When everything works as normal, the kept sound is thrown away at once.

### Checked before this build
- On a test iPhone without a speech model: the recording went on, the sound was kept (about 1 MB for 5 seconds), and it waits to be written up. Before, the same press showed "Nothing saved".

### Not checked yet
- Writing the words from a kept sound, on a real iPhone.

## Build 373 · 2 December 2026

**A ready check before you record, and both your languages fetched.** (iPhone and iPad; the Languages line also on the Mac.)

### New
- Settings › Voice has two more lines under **Get ready**: **Languages** ("English ready · Swedish ready") and **Calendar** ("Allowed"). Each shows a green tick when it is fine. **Ready to record** shows only when all five lines are green.
- **Get ready** now fetches Apple's English and Swedish speech models both, and asks once for the calendar (meetings you say go there). So changing the language never waits for a download, and the first meeting never stops at a question.

### Checked before this build
- On a test iPhone: the recording page, live words, **Stop**, the sorted list, a change to **Note**, **Create all**. Afterwards the action was in the Inbox, the note in Resources (linked to the voice note), and the meeting "Call Anna" in the calendar on Saturday 5 December, all day.
- On a Mac: a real recording through the microphone with Apple's US English model: words heard, written up and filed.

## Build 372 · 2 December 2026

**Record a Thought starts listening at once, also right after the language change of build 370.** (iPhone and iPad.)

### Fixed
- Build 370 moved English to Apple's US English speech model. When that model was not on the iPhone yet, a press showed "Nothing saved" and the words "… is not subscribed to transcription.en". Found on the test iPhone before anyone used it.
- Now PARAGON asks Apple for the language first (it "reserves" it), and when the best model is not on the iPhone yet, it records with an English model that is already there and fetches the US English one in the background for next time. A press never waits for a download.
- **What the last presses did** says which model was used, and when one is fetched for next time.

## Build 371 · 2 December 2026

**After Stop, PARAGON sorts what you said into actions, meetings and notes.** (iPhone and iPad only.)

### New

- **What I heard.** After you press Stop on the recording page, PARAGON sorts your words into **Action**, **Meeting** and **Note**. Each item is a small card:
  - its kind: **Action** in green (goes to the Inbox, or to today's note for Record into Today's Note), **Meeting** in blue (goes to your calendar), **Note** in orange (a note in Resources);
  - where it goes or when, for example "Fri 4 Dec · 10:00" or "No day heard · today, all day";
  - the words;
  - three buttons, **Action**, **Meeting** and **Note**, to change the kind;
  - **Create**. A made item shows **Created**.
  - **Create all N** makes all the items that are left at once.
  - **Open the note** and **Done** stay.
- **Actions** are put in the Inbox at Stop, as before. Nothing is lost if you never look. **Create** on such an action only confirms it. If you change an action to a meeting or a note and press **Create**, it leaves the Inbox when you close the page.
- **Meetings.** PARAGON reads the day and time from your words ("Friday at 10", "tomorrow 14:00"). A meeting is one hour long. With no time it is all day. With no day it goes on today, all day, and the card says so first. It goes to the calendar chosen in Settings › Apple Calendar › Time blocks go to. The first time, PARAGON asks to use your calendar.
- **Notes** are made in Resources. The first words are the title. The note is linked to the voice note.
- Before: the page showed only the tasks found, each with a switch.
- Now: tasks, meetings and notes, each as a card.

### What is not there

- When the summary comes late (the phone was locked for a long time), the page shows the tasks only, not meetings and notes.
- Meetings and notes are not made on the Mac.
- PARAGON does not invite other people to a meeting.

## Build 370 · 2 December 2026

**Record a Thought now opens PARAGON on its recording page. The speech language is fixed.** (iPhone and iPad only.)

### Changed

- **Record a Thought and Record into Today's Note open PARAGON.** This is for the Action Button, Siri and Shortcuts. PARAGON comes to the front on its large recording page.
  - You see your words while you speak.
  - After you press Stop, you see the title, the summary and the tasks. The page stays until you press **Done**.
  - Before (builds 358 to 369): PARAGON stayed closed. Only a small card on the Lock Screen and the red dot at the top showed that it recorded.
  - Now: the page opens. The Lock Screen card is still there.
  - When the iPhone is locked, it asks for Face ID first.
- **Record a Thought on Screen** does the same as before. It is now the same as Record a Thought.

### Fixed

- **Wrong words in English.** An iPhone set to English with the region Sweden gave your English to Apple's English (Singapore) speech model. The words came out wrong. Now PARAGON uses the main model of the language: English (US) for English, Swedish (Sweden) for Swedish, German (Germany) for German.
  - Tip: when you speak Swedish, choose **Svenska** in Settings › Voice › Language. The phone's language is English.
- **Title, summary and tasks in the language you spoke.** The title, the summary, the tasks, the key points and the part headings are now written in the language you spoke, named exactly. Before, the model was only told "the language of the note". Once it wrote a Spanish title ("¿Qué está ocurriendo?") for English words.

### What is not there

- PARAGON cannot tell by itself if you speak English or Swedish. One recording uses one language: the one in Settings › Voice.

## Build 369 · 26 November 2026

**One line on Today: what AMS Triathlon Training says for today.** (iPhone, iPad and Mac. It needs AMS Triathlon Training 2.8 or newer on the same device.)

Before, Today showed no training. Now one short line stands under **Now** and **Then**, for example **Training: Run 45 min**. It only shows what Triathlon wrote. PARAGON never changes anything there.

### New

- **The "Training:" line on Today.** It sits under the Now and Then lines and above **This week**, in one row, and it is cut off at the end if it is too long. It has a small "opens another app" mark at its end.
- **What it says.**
  - One session to do: **Training: Run 45 min**. Without a length, only **Run**.
  - Several sessions, in Triathlon's order: **Training: Swim done, Run 45 min**. A session that is missed says **missed**, for example **Bike missed**. Rest sessions are left out.
  - Everything done: **Training: done**.
  - A rest day: **Training: rest day**.
- **A press opens it in AMS Triathlon Training.** When exactly one session is still to do, it opens that session. In every other case it opens Triathlon's Today page. Nothing is logged or changed in Triathlon by this. There is no Done button here.
- **Not while you pick.** While **Today** is picking tasks, the line is not drawn, like the week's goal line.

### What is not there

- **No line at all** when Triathlon has not been opened today on this device, when its note is older than 36 hours, when it is from another day, when Triathlon is not installed, or when it is a newer kind of note than PARAGON knows. PARAGON does not ask you to open Triathlon.
- **It needs AMS Triathlon Training 2.8 or newer on the same device.** The iPhone's note does not travel to the iPad or the Mac: on each device, Triathlon must have been opened that day.
- **It is read when PARAGON comes to the front and when Today appears.** It does not change while Today stays open and Triathlon is used in the meantime.
- **Not tried on real devices before it went up:** reading Triathlon's note on a real iPhone, iPad and Mac, and, on the Mac, whether a sandboxed Mac app may read it. Pictures were made with a made-up note.

### Fixed

- Nothing in this build.

## Build 368 · 24 November 2026

**PARAGON and Finance Steward talk to each other: projects and events.** (iPhone, iPad and Mac. It needs Finance Steward 0.16 or newer on the same device.)

Before, a project in PARAGON and an event in Finance Steward (a race or a trip) did not know about each other. You kept the two in step by hand, and nothing in PARAGON showed what an event costs. Now you can link a project to an event, each app can open the other, and the weekly review has a new last step, **Events ahead**.

### New

- **Open in Steward.** On a project that is linked to an event, the project's menu (on its page and on its row) has **Open in Steward**. It opens Finance Steward on that event.
- **Make a Steward event.** On a project that is not linked, the same menu has **Make a Steward event** instead. It opens Finance Steward on a new event, already filled in with the project's name and its deadline as the first day. You check it and save it there.
- **"Steward event" on the project's page.** A linked project shows one more small fact among its facts, **Steward event**. Press it and you are in Steward on that event. It is a fact in words, not a new mark. There is no money on the project page (see below).
- **Projects that Steward makes or links.** When you make an event in Finance Steward and leave its switch **Also make a project in PARAGON** on, PARAGON makes a project with the event's name, and its deadline is the event's first day. You can also link an event to a project you already have; Steward lists your live projects. If you link an event to a project that was linked to another event, the old link is taken off. If you take the link off, or remove the event, the project stays and only the link goes.
- **Days in step: PARAGON side.** When you change the deadline of a linked project, PARAGON asks: "Move the event in Steward to start on <day> too?" with **Move the event** and **Only here**. **Move the event** moves the event's first day and keeps its length. **Only here** changes only the project.
- **Days in step: Steward side.** When you move the event in Steward and say yes there, the deadline of the project in PARAGON is moved to the new first day.
- **"Mark the project done?"** When an event is finished in Steward and its project is still running, PARAGON asks once, in a card like "What is next?": "<event name> is finished in Steward. Mark the project done?" with **Mark done** and **Not now**. **Not now** is remembered: PARAGON does not ask again, on any of your devices.
- **A new last step in the weekly review: 10. Events ahead.** It sits after step 9 and before **Review done**. It lists every Steward event that is running now or starts in the next 8 weeks and is not finished. Each row shows:
  - the event's name and its days,
  - "Planned 9 800 kr · spent 6 400 kr",
  - the name of its project, when it has one (press it and the project opens),
  - **Open in Steward**.
  Under the list one line says "As Steward knew it on 2026-11-24." The day is the last time Steward wrote its list on this device, so you can see how fresh the money is.
- **Two empty texts.** When there is no event in the next 8 weeks: "No events in the next 8 weeks." When PARAGON has never seen Steward's list on this device: "Open Finance Steward once on this device, then its events show here."
- **"Talk about it" tasks from Steward.** When, in Steward, you flag a purchase that belongs to an event linked to a project, a task arrives in that project: "Talk about it: <shop>, 2026-11-12". It has no amount. Taking the flag off in Steward leaves the task where it is.

### Changed

- **Step 10 in the weekly review.** Before, the review had 9 steps and **Review done** stood under step 9. Now there are 10 steps and **Review done** stands under step 10. Like every part, step 10 folds, and it never gets a tick and never opens by itself.
- **PARAGON now looks for messages from Steward** when it opens and when it comes to the front, and writes its own list of projects for Steward at the same moments and after you change a project.

### Fixed

- Nothing in this build.

### What is not there

- **No money on the project page, in the Projects list or anywhere else but the review step.** You chose this. Over-plan is not shown as "needs a look", and Anna does not see it.
- **A message waits until the other app is opened on the same device.** If you move a deadline in PARAGON, the event in Steward moves when Steward is next opened on that device (or comes to the front). Your other devices then follow through each app's own sync.
- **The money in Events ahead is as fresh as Steward's last opening on that device.** The line under the list names the day.
- **Both apps must be on the same device**, and Finance Steward must be 0.16 or newer. Without it, the menu entries open nothing and the review step says to open Steward once.
- **A purchase flagged before its event is linked** makes no "Talk about it" task later.
- **Not tried on real devices before it went up:** two real apps handing over on a real iPhone, iPad and Mac.

## Build 367 · 24 November 2026

**The Inbox: the newest line on top, and the whole text of a long line.** (iPhone, iPad and Mac. This build also carries the live page of build 366, which did not reach the iPhone on its own.)

### Changed

- **The newest line is on top.** Before, the Inbox listed its lines in the order they were captured, the oldest first, so a new capture was at the foot of the list. Now the line captured last is first. The **Notes** part under the tasks is turned round the same way.
- **Only the list on screen is turned round.** The Inbox note itself is written as before: a new capture goes to the end of the note. Nothing in your notes, in Apple Reminders or in sync changes.
- **Everything that walks the lines follows the new order:** the arrow keys on the Mac, the line that is picked next after you file or tick one, and **Select all**.

### New

- **A long press shows the whole text (iPhone and iPad).** Before, a line showed 2 lines of its words and the rest was cut off with "…". Now a long press on a line shows a card with all its words (and its date, when it has one) above the menu you already know (**Move to**, **Turn into a note**, **Snooze until…**, **Rename…**, **Delete**). Tap beside it to close it.
- **The line you pick shows all its words.** Tap a line and it opens to its full length, right above the buttons **Today**, **Tomorrow**, **Pick a date** and **File it**. The other lines still show 2 lines. This is on the Mac too. On the Mac the **File it** column on the right has always shown the picked line whole; a right-click on the Mac shows the menu without the card.

### Fixed

- Nothing in this build.

Not yet tried: a real iPhone, iPad or Mac. The card on a long press was not seen on a screen. One small test covers the order rule, and the screen test of a capture now also checks that the new line stands above the older one.

## Build 366 · 24 November 2026

**A large live page for Record a Thought, and it stays after Stop.** (iPhone and iPad only. The Mac is unchanged.)

Why: the Lock Screen card is small, and iOS turns a locked screen dark after some seconds. No app can change either. iOS allows a Lock Screen card 160 points of height, and no app may keep a locked screen lit. So the large page is inside PARAGON, where both are possible.

### New

- **The live page.** While a recording runs and PARAGON is in front, a large dark page fills the screen. It shows:
  - a red dot and "Listening · Inbox" (or "Listening · Today's note"),
  - the running time, large,
  - **Key points so far**: up to 3 key points, larger than on the card (when **Key points while you speak** is on),
  - what you said, in large letters, the newest words at the foot. The page shows about 700 letters; the Lock Screen card shows 110,
  - "1 task heard · 1 marked" when there are any,
  - 4 large buttons: **Mark**, **Pause** (then **Go on**), **Stop to Today** (it reads **Stop to Inbox** when the recording was started for today's note) and the red **Stop**.
- **The screen stays on.** While the page is open and you record, and while PARAGON writes the thought up, the iPhone does not turn the screen dark. The page says so: "The screen stays on while this page is open and you record."
- **After Stop the page stays.** It says "Writing it up…", then "Saved to Inbox" (or "Saved to today's note"), and shows:
  - "Recorded 1:12 · saved to the Inbox",
  - the **title**, in a field you can change,
  - the **Summary**, whole (the Lock Screen card cuts it at 240 letters),
  - **Key points while you spoke**,
  - the tasks under "3 tasks found" (or "1 task found", "No tasks found"), each with a switch. Switch off a task you do not want; it is taken out of the Inbox (or of today's note) when you press **Done**,
  - 3 buttons: **Open the note**, **Throw it away** (the note goes to **Deleted** for 30 days) and **Done**.
- **It stays until you press Done.** The line "This page stays until you press Done." says so. The screen is kept lit for 2 more minutes after the thought is saved; after that the iPhone's own Auto-Lock decides again, and the page is still there when you unlock.
- **How you get to the page.**
  - Press the Lock Screen card, or the red dot at the top of the screen (the Dynamic Island), while it records. PARAGON opens on the live page. (The iPhone asks for Face ID first when it is locked.)
  - Or open PARAGON while it records.
  - Or use the new action **Record a Thought on Screen** (next point).
  - If you recorded with the iPhone locked and open PARAGON afterwards, the page shows the result of that recording.
- **A new action: Record a Thought on Screen.** It is in the **Shortcuts** app under PARAGON, with an eye on its tile. Say "Record on screen in PARAGON" or "Record a thought on screen in PARAGON". It opens PARAGON on the live page and starts recording; a second press stops. You can put it on the Action Button: Settings app › Action Button › Shortcut › PARAGON › Record a Thought on Screen. The iPhone must be unlocked for it (Face ID), because it opens an app.
- **Record a Thought is unchanged.** It still does not open PARAGON. You choose which of the two actions is on the Action Button.
- **Hide.** While it records, **Hide** at the top right takes the page away and the recording goes on. The Lock Screen card and the red dot still show it. The page comes back the next time PARAGON comes to the front while it records.
- **Nothing heard.** The page says "Nothing heard — nothing saved" and has **Done**.

### Changed

- **Check the thought.** While the live page is up, the card **Check the thought** does not open: the page does the same job (title, tasks with switches, **Throw it away**). When you record without the page (you pressed **Hide**, or PARAGON was closed by iOS meanwhile), the card comes as before.
- **PARAGON has 9 actions on the iPhone and the iPad now** (8 before). The Mac still has 6.
- **A new text size, "Reading"** (Apple's Title 2 on the iPhone), for words meant to be read from a little way off. Only the live page uses it.

### Not changed

- **The Lock Screen card.** Its size and the dark screen are iOS's own. To keep the card in sight on a locked iPhone, turn on Settings app › Display & Brightness › **Always On Display**.
- **The Mac.** Its floating card is as in build 365 (it still goes 5 minutes after it says "Saved").

### Fixed

- Nothing in this build.

Not yet tried: a real iPhone or iPad. No screen here could show the page, so its look was not seen before it shipped. One new screen test starts a sample recording, waits for the page with the filed thought, checks that it stays, and closes it with **Done**. Four small tests cover the rules (when the page comes up, how long the screen stays lit, the words).

## Build 365 · 23 November 2026

**Orange means one thing, a number on Mine, and recording a thought on the Mac.** (The colours and the Mine number are on the iPhone, the iPad and the Mac. Recording is new on the Mac.)

### New

- **Record a thought on the Mac.** Before (up to build 364), **Record a Thought** worked on the iPhone and the iPad only, and the Mac only showed the notes. Now the Mac records too, with macOS 26 or newer. There are 3 ways to start:
  - **File** menu › **Record a Thought**, keys Option-Command-R. While it records, the same item reads **Stop Recording**.
  - **File** menu › **Record into Today's Note**.
  - The button **Record a thought** in PARAGON's menu bar window (the quick capture window behind the mark in the menu bar).
- **A card while it records.** A small dark card floats at the top right of the screen, above every window. It shows a red dot, "Listening · Inbox" (or "Listening · Today's note"), the running time, the last words heard, up to 3 key points (when **Key points while you speak** is on), "1 task heard · 1 marked" when there are any, and 4 buttons with words: **Mark**, **Pause** (then **Go on**), **Stop to Today** (it reads **Stop to Inbox** when the recording was started for today's note) and the red **Stop**. You can drag the card to another place.
- **A card after Stop.** It says "Writing it up…", then "Saved to Inbox" (or "Saved to today's note") with the title, how many tasks were found and the summary, and 2 buttons: **Open** (opens the new note in PARAGON) and **Close**. The saved card stays 5 minutes, then goes by itself. When nothing was heard it says "Nothing saved" and goes after 30 seconds.
- **What is made is exactly what the iPhone makes:** a note in **Resources** with the tag voice (**Summary**, **Tasks**, **Full text**), the tasks, and one line in the Inbox, or in today's note. Saying "task", "idea", "title", "tag …" and "stop recording" works the same. **Check after filing** and **Read the summary aloud** work the same. A recording stops by itself after the same longest time as on the iPhone (30 minutes).
- **Settings › Voice on the Mac.** Before, there was no Voice part in the Mac's Settings. Now it has **Voice language** (Mac's language, English, Deutsch, Svenska), **Key points while you speak**, **Check after filing**, **Read the summary aloud**, the lines **Microphone** and **Speech model** (a green tick when ready, the "!" badge when something is missing), the button **Get ready** (asks for the microphone once and fetches Apple's speech model) and **Copy what the last recordings did**.
- **Write it up again on the Mac.** On the **Voice notes** page, **Write it up again** was on the iPhone and the iPad only. Now the Mac has it too.
- **Who does the work.** The words are written on the Mac itself by Apple's speech-to-text. The title, summary, tasks and key points need Apple Intelligence. Without it the words are still filed, with the first words as the title.
- **Still iPhone only:** the list **Words it mishears**, **Summary in English**, the Action Button, Siri and Shortcuts actions, the Control Center buttons and the Lock Screen card.
- **A number on Mine.** In **All actions**, the row **WHO** had one box, **Mine**, with no number. Now it reads **Mine 12**: the number of open actions that are yours, with the other boxes and the search words as they are. It is the number of rows you see once the box is ticked, and the same whether the box is ticked or not. **Mine 0** means none are yours right now. VoiceOver says "Mine, 12 tasks, ticked" (or "not ticked"; "Mine, 1 task" for one). The line under the boxes still says **Mine**. The other boxes are unchanged.

### Changed

- **Orange means one thing.** Before, orange meant 4 things: needs a look, plan time blocks, the focus timer and the morning. Now orange means only "needs a look".
  - **Plan blocks and the focus timer are copper brown.** By day #8E4B2A (before #C05E0C), at night #E0946A (before #F2A45C). This moves the plan blocks and their capsules in **Plan**, the **Today's plan** widget, the focus bar, the **Now** line on **Today**, the timer mark in the Mac's menu bar, and the Lock Screen card and Dynamic Island of the timer. White words on it by day read 6.6 to 1; dark words at night 8.6 to 1. The strength of the plan block (22 % fill, coloured words and edge) is as before.
  - **The morning is morning coral.** By day #C8553D (before #D4640A), at night #F08A74 (before #FFA23A). This moves the **Start** button on **Today** and the Start the day colours. White words by day read 4.4 to 1, as with the old orange (small words are made deeper by the app's own rule); dark words at night 8.6 to 1.
  - **Warnings stay orange** (#D4640A by day for the shape, #B35300 for warning words, #FFA23A at night): **Review**, goal flags, the **Done** waiting day, the notice boxes, sync problems and the iCloud lines.
- **Docs:** **How it works**, the guide, the words list and the look list name the new colours and the new Mac recording.
- **Signs in this app** now says: orange = needs a look only; copper brown = plan blocks and the focus timer; morning coral = the morning; a red dot on the Mac's recording card = recording now (the same as on the iPhone's Lock Screen card).
- **The header's "Actions 12"** is unchanged. It does not count the search words; **Mine 12** does, so while you search the two numbers can differ.

### Fixed

- Nothing in this build.

Seen before shipping: on the iPhone simulator, **Today** and **Plan** by day and by night (the **Start** button in coral, a time block in copper). On the Mac: the recording card in its 8 states and the menu bar button as pictures drawn by the app itself, and one sample recording in the test copy from the card to the note in **Resources** and the tasks in the Inbox (Apple's AI on the Mac wrote the title, the summary and 3 tasks).

Not seen: the real floating card on the Mac's screen, a click on its buttons, the **File** menu items, **Settings › Voice** on the Mac, a recording with a real voice on the Mac, the new colours on the Mac, and the number on **Mine** on a screen (it has a small data test).

## Build 364 · 23 November 2026

**Key points in the note.** (iPhone and iPad only; the Mac is unchanged. The Mac only shows the notes.)

### New

- **The key points can now stand in the note.** Before (build 363), the key points were only on the Lock Screen card. When the summary came late (the phone was locked, so Apple's AI did not finish within 20 seconds), the new note's **Summary** part held only the line "The summary is still being written. PARAGON adds it the next time it opens." Now, when the card had key points at **Stop**, the **Summary** part reads:
  - "Key points while you spoke:"
  - one dash line for each key point (up to 3)
  - an empty line
  - "The summary is still being written. PARAGON adds it the next time it opens."
  So the note is useful at once, also on the Mac and on the iPad through iCloud.
- **The late summary takes their place.** When PARAGON is opened next and the full summary is written, the line "Key points while you spoke:" and its points are taken out and the summary stands in their place. The waiting line goes too. The tasks are added as before.
- **If no summary can be made then either,** the key points stay as the summary and only the waiting line is taken out. Before, the note then said "No summary…".
- **Key points but no summary at Stop.** If at **Stop** Apple's AI had given key points but then gave no summary at all, the key points now stand under **Summary**. Before, the note said "No summary: Apple Intelligence was not available on this phone."
- **One line in the short views.** Where PARAGON shows a note's summary in short (the **Check after filing** card after a recording, and the short preview of a voice note), a note that has only key points now shows them in one line, with " · " between them. Before, the card showed no summary there and the preview showed your first words.

### Changed

- **The words under the Voice rows** (Settings › **Voice**) now say: "With Key points while you speak, the Lock Screen card lists up to 3 key points of what you have said so far; when the summary comes late, they stand in the note until it arrives. It needs Apple Intelligence." Before: "With Key points while you speak, the Lock Screen card lists up to 3 key points of what you have said so far; it needs Apple Intelligence."
- **No key points, no change.** With no key points (the switch is off, fewer than about 30 words were said, or there is no Apple Intelligence) the note is written exactly as before.
- **Your own changes win.** If you have changed the note yourself so the waiting line is gone, PARAGON touches nothing, as before.
- **No new switch, no new mark, no new colour.** In the note, a dash line under "Key points while you spoke:" is one key point.

### Fixed

- Nothing in this build.

Not yet tried: a real iPhone. The late path was not seen with the phone really locked. One new small test covers the rule: the key points in the note, replaced by the late summary, and kept when no summary comes.

## Build 363 · 23 November 2026

**Key points while you speak, and a summary that stays.** (iPhone and iPad only; the Mac is unchanged.)

### New

- **Key points while you speak.** While **Record a Thought** (or **Record into Today's Note**) is recording, the Lock Screen card lists up to 3 key points of what you have said so far, one short line each with a small bullet in front. They come from Apple's own on-device AI (Apple Intelligence), on the phone: free, private, no internet.
- **When they come.** The first key points come once you have said about 30 words. After that PARAGON asks again when you have said 25 more words and at least 20 seconds have passed. New points replace the old ones. The old ones stay on the card until the new ones arrive, so the card is never empty in between.
- **One line of live words under them.** Under the key points there is one line with the last words you said, live, as before. Before, the card had two lines of live words and no key points. "1 task heard" and "N marked" now stand in front of that one line.
- **One row of buttons.** **Mark**, **Pause** (**Go on**), **Today** or **Inbox**, and the red **Stop** are now in one row under the words. Before, they were in two rows of two. Their order and what they do is unchanged.
- **Until the first key points arrive, the card looks exactly as before:** two lines of live words and two rows of buttons. It also stays as before when the switch is off or the phone has no Apple Intelligence.
- **The Dynamic Island, opened, shows the same:** the key points, the line of last words and the one row of buttons.
- **Short lines.** Each point is at most one line: 70 letters, cut at a whole word with "…". Of a very long recording the newest 6,000 letters are summed up.
- **The key points do not go away.** They stay on the card while you pause ("Paused · Inbox") and while the card says "Writing it up…" after **Stop**.
- **The saved card shows the summary and stays.** After **Stop** the card says "Saved to Inbox" (or "Saved to today's note") with the title and "N tasks found", as before, and now under them the summary: up to 4 lines, at most 240 letters. When the summary comes late (the phone is locked, see **When something is missing** in **Record a thought**), the card shows the last key points instead. Before, the saved card went away after 3 minutes. Now it stays on the Lock Screen for up to 4 hours, or until you swipe it away or start the next recording. Four hours is the longest Apple allows. The "Nothing heard — nothing saved" card still goes after 1 minute.
- **A new switch:** Settings › **Voice** › **Key points while you speak** (on at start). The words under the Voice rows say: "With Key points while you speak, the Lock Screen card lists up to 3 key points of what you have said so far; it needs Apple Intelligence."
- **More lines in "What the last presses did"** (Settings › **Voice**): "Key points: shown after N words." the first time they show in a recording; "Key points: the iPhone did not answer (reason)." the first time an ask fails; "Key points: stopped asking after 3 tries without an answer."; and "Key points: Apple Intelligence is not available, so the card shows your words only."

### Changed

- **The key points are only on the card.** The note is written as before: **Summary**, **Tasks**, **Full text**. Nothing in notes, the Inbox, tasks or sync changes.
- **Stop does not wait for them.** When you press **Stop**, an ask for key points that is still out is dropped, so the write-up is not kept waiting.

### Fixed

- Nothing in this build.

Not yet tried: a real microphone on a real iPhone, and whether Apple's AI answers fast enough while the phone is locked (iOS slows it down then). If it does not answer, the card shows your words as before and **What the last presses did** says why. Seen on the iPhone simulator only.

## Build 362 · 22 November 2026

**All actions: a Mine box, so you see only your own tasks.**

### New

- **Mine (new).** On **All actions**, under **Filter**, there is a new row called **WHO**, after **Tags**, with one box: **Mine**. Tick it and the list shows only your actions. Hold the pointer over the box and it says: "Only your actions: those with your name or no name".
- **What counts as yours.** A task is yours when **Who does it** is your name (it does not matter whether it is written in capitals or small letters), and also when the task has no name at all: in your own projects nobody else does the tasks, so a task without a name is yours. A task that names somebody else, for example Anna, is left out.
- **It works with the other boxes.** Like every row, **Mine** is added to the others: tick **Mine** and **Overdue** and you get your own overdue tasks. The line under the boxes says **Mine** while the box is ticked, and **Clear** unticks it with the rest.
- **Your name is needed.** PARAGON can only tell whose a task is when it knows who you are. The **WHO** row therefore shows up once **Your name** is set, which happens the first time you share a project (**Share** window, since build 361). Until then the row is not there, and nothing looks different. A ticked **Mine** box always stays on the screen, so you can always untick it.

### Changed

- Nothing else. The other boxes, **Waiting for** and the task rows work as before.

### Fixed

- Nothing in this build.

Not yet tried with two real people on a shared project.

## Build 361 · 22 November 2026

**Shared projects: share a project with Anna, and say who does each task.**

- **What the name on a task means.** It says who is responsible for the task, not who made it. A task made by you can be Anna's to do, and the other way round.
- **Share this list… (new).** On any project or area page, the fact **Reminders list:** in the panel under the title is now a small pop-up with **Share this list…**. Before, it was a plain fact with nothing to press. It opens a window called **Share** with three things:
  - **Your name.** Kept for the whole notes folder, so it is the same on all your devices.
  - **Shared with.** One or more names, separated by commas.
  - **The steps in Apple Reminders.** Open Reminders, press and hold the list with the project's name (on the Mac: right-click it), choose **Share List**, and invite the person.
  - The other person accepts, makes a project with the **same name** in her PARAGON, and shares it the same way (her name, shared with you).
  - **Cancel** and **Save**. When the project is already shared, there is also a **Stop sharing** button.
- **"Shared with Anna" (new).** A shared page shows **Shared with Anna**, with a two-people mark, in the panel under the title. Press it to open the same **Share** window.
- **Who does it (new).** The menu of each task in a shared project has **Who does it**, with the names (your own name and the people the project is shared with) and **Nobody**. The chosen name shows at the far right end of the task's row, in small grey words. In the note it is written as `@who(Anna)` at the end of the line.
- **In Apple Reminders.** The reminder's notes now start with a line **Who: Anna**. Change that line in Reminders and the task in PARAGON changes; change it in PARAGON and the line changes. The notes also get a line `ams-para-from: Martin`. That is PARAGON's own mark: it tells each app which tasks came from the other person. Leave it alone.
- **Fixed: tasks from the other person's PARAGON were skipped.** Before, each PARAGON passed over the tasks that another person's PARAGON had put into a shared Reminders list. Now, in a shared project, both PARAGONs take in each other's tasks, ticks, dates and who does it. Before, a task Anna made did not reach your note; now it does. Tasks typed straight into Apple Reminders come in as before, with no name.
- **A limit.** Apple's own **Assign** in shared Reminders lists cannot be seen by PARAGON, because Apple gives apps no way to read it. Use the **Who: …** line or PARAGON instead.
- **Not shared, nothing changes.** A project with no one in **Shared with** works exactly as before. No name shows, and the reminder's notes get no **Who:** line.
- **Not tried with two real people yet.**

## Build 360 · 22 November 2026

**Record a Thought: fixed the crash when you pressed the Action Button (build 358).**

- **What Apple's crash report said:** "AMS PARAGON Crashed" came from iOS 27 itself. iOS stops an app when a recording action ends with the microphone on but no recording shown on the Lock Screen. Build 358 started the microphone first, and iOS still refused the Lock Screen card, so iOS stopped PARAGON.
- **Why iOS refused the card:** iOS lets an app start a Lock Screen card from the background only when the action says it starts one. The focus timer's start has said so since build 317, and it works on your iPhone. **Record a Thought** did not say so. Now it does.
- **Now the card comes first, and the microphone only after it.** If iOS ever refuses the card, the microphone stays off and the press says why. No crash.
- **Music comes back.** Other sound (music, a podcast) is turned down while you record. Before, it stayed turned down after the recording. Now it comes back up when you stop.
- **Build 359 was not sent to TestFlight.** Its change comes with this build: tasks the AI words differently are kept.
- **Not tried on a real iPhone yet.**

## Build 359 · 22 November 2026

**Record a Thought: tasks the AI words differently are kept again.**

- **The fault (build 357):** a task from the AI was kept only when at least half of its longer words were words you said. That was too strict. A task the AI put in its own words could be dropped, for example "Call the plumber about the leak" when you said "ring the plumber".
- **Now a task is kept when at least one real word in it is a word you said** ("the", "and", "und", "och" and other small words do not count). Tasks the AI made up still go: "Respond using the following JSON…" has no word you said. A task that names "JSON" or "schema" is always left out unless you said that word.
- Found by reading the code again before you met it. Nothing else changed.

## Build 358 · 22 November 2026

**Record a Thought works as we designed it: one press, and PARAGON does not open.**

- **A press does not open PARAGON any more.** Press the Action Button anywhere. The recording starts, the phone gives a short tap, and the recording shows on the Lock Screen and in the Dynamic Island. Press again (or **Stop** on the Lock Screen) to stop. The card then says what was saved.
- **Why builds 355 to 357 opened PARAGON:** iOS refuses the Lock Screen card to an app in the background while it is not recording yet. Build 352 asked for the card a second time once the microphone ran, and then it worked. Build 354 stopped at the first refusal instead, and build 355 opened PARAGON to get around it. That was my mistake. Now PARAGON starts the microphone first and asks for the card after that.
- **Nothing you say at the start is lost.** Apple's speech-to-text gets ready while you already speak. What the microphone heard meanwhile is kept and written down once it is ready.
- **Build 357 was not sent to TestFlight.** Its two fixes come with this build: no white card with only **Done**, and no tasks you did not say.
- **Not tried on a real iPhone yet.** If a press does nothing, send a screenshot of Settings › **Voice** › **What the last presses did**.

## Build 357 · 22 November 2026

**Record a Thought: no empty card, and no tasks you did not say.**

- **Recording works.** Your log and the saved thought from build 356 show it: a press opened PARAGON, the recording ran for 1:12, and your words were saved ("It doesn't work. This is what happens.").
- **The white card with only Done is gone.** After a press, iOS showed a white card at the top with nothing in it but **Done**. PARAGON caused it: the action gave iOS an empty answer. It made it look as if nothing was recording. Now there is no card. PARAGON shows a short message at the foot of the screen instead: "Recording. Press again to stop." when it starts, and "Saved to the Inbox: …" (or "Nothing heard, so nothing was saved.") when it stops.
- **A task you did not say is left out.** Your thought got the task "Respond using the following JSON…". You did not say that. It is a line from the instructions that Apple's model gets, and the model gave it back by mistake. Now a task from the model is kept only when at least half of its longer words (four letters or more) are words you said. This also applies to **Write it up again**. Tasks you said with the word "task" are always kept, as before.
- **What the last presses did** now also says when iOS takes the microphone away during a recording (for example a call or Siri), and when it gives it back.
- **Not tried on a real iPhone yet.**

## Build 356 · 22 November 2026

**Record a Thought: fixed "OSStatus error -50".**

- **What the last presses page showed:** every press stopped at the line "Sound: set to recording failed". That is the step where PARAGON tells iOS how it will use the microphone. PARAGON asked for a mode that is meant for playing speech, and iOS refused it together with recording.
- **Now PARAGON asks for the same mode as Dictate in Capture**, which records on your iPhone. If iOS ever refuses that mode too, PARAGON tries the plain mode before it gives up, and **What the last presses did** says so.
- **Not tried on a real iPhone yet.**

## Build 355 · 22 November 2026

**Record a Thought: a press opens PARAGON, and recording works again with PARAGON open.**

- **What the last presses page showed** (your screenshot from build 354): with PARAGON closed, iOS refused the Lock Screen card with the words "Target is not foreground". So iOS does not let an app that is not on screen start the card, and without the card it stops the recording. Live Activities were on; that was not the cause.
- **Now a press of the Action Button opens PARAGON** and starts the recording there. After that you can go back to the Home Screen or lock the phone: the recording goes on, with the red dot and **Stop** on the Lock Screen. With the phone locked, iOS asks for Face ID or the passcode first. A second press (or **Stop** on the Lock Screen) stops and files it.
- **Fixed: "OSStatus error -50" with PARAGON open.** Build 353 started the microphone before Apple's speech-to-text was ready, to beat a time limit in the background. With PARAGON on screen the microphone then failed. The order is back to the one of build 352, which recorded: speech-to-text first, then the microphone.
- **What the last presses did** now names the step that failed (for example "Microphone: start failed"), not only Apple's number.
- **Not tried on a real iPhone yet.**

## Build 354 · 21 November 2026

**Record a Thought: PARAGON now says why a press from the Action Button did nothing.**

- **The fault:** with PARAGON closed, a press of the Action Button showed nothing and recorded nothing. No message came either. iOS lets an app record in the background only while the recording shows on the Lock Screen (a Live Activity). If iOS did not show that card, PARAGON did not notice, and iOS stopped the recording at once without a word.
- **Now a press says so.** If the Lock Screen card cannot be shown while PARAGON is not on screen, the press stops and says why, for example: "Live Activities are turned off for PARAGON. … Turn on Live Activities in the Settings app › Apps › PARAGON, then press again."
- **New line in Settings › Voice: Live Activities** (On or Off), between **Microphone** and **Speech model**.
- **Each line has a sign now**, the way the Safety section does it: a green tick when it is fine, the orange **!** when it needs a look. When all three are fine, there is no grey button any more: the last line says **Ready to record** with a green tick. Otherwise the button says **Get ready**.
- **New: What the last presses did**, at the foot of Settings › Voice. It lists each step of the last presses with the time: whether PARAGON was on screen or in the background, whether the Lock Screen card was shown, whether the microphone listened, whether the speech model was ready, when the first words were heard, and how the stop ended. **Copy all lines** and **Clear the list** are on the page. If a press still does nothing, a screenshot of this page shows where it stopped. If the page stays empty after a press, the press never reached PARAGON.
- **Not tried on a real iPhone yet.**

## Build 353 · 21 November 2026

**Record a Thought from the Action Button: Get ready first.**

- **The fault:** pressing the Action Button with **Record a Thought** ended with a "timeout" message. PARAGON had never asked for the microphone and had never got Apple's speech model. A press from the Action Button runs while PARAGON is not on screen. There iOS cannot show the microphone question, and the press may not wait minutes for a download. So the press waited until iOS stopped it.
- **New: Get ready** in Settings › **Voice** (iPhone and iPad). Two lines say how things stand: **Microphone** (Allowed, Not asked yet, or Not allowed) and **Speech model** (Ready, or Not on this iPhone yet). Press **Get ready** once: the iPhone asks whether PARAGON may use the microphone, then gets the speech model (use Wi-Fi). When both are done the button says **Ready**.
- **Now a press from the Action Button never waits for this.** If the microphone was not allowed yet, it says at once: "PARAGON has not been allowed to use the microphone yet. Open PARAGON › Settings › Voice and press Get ready." If the speech model is missing, it starts getting it and says so. It does not record that time.
- **Fixed: "PARAGON is still writing up the last thought" after a recording.** After you stop, PARAGON gives Apple's model 20 seconds to write a title and a summary. When it takes longer, the words are filed with the first words as the title, and the summary is added the next time PARAGON opens. That limit did not work: PARAGON still waited for the model, which can take minutes while the phone is locked, and refused the next recording all that time. Now it stops waiting at 20 seconds, as it should. Two other waits got a limit too (the end of the speech-to-text, and the chapter headings of a long recording), and summaries that are added later no longer block a new recording.
- **Fixed: "timeout" when PARAGON was closed.** When PARAGON was not open, a press of the Action Button first had to start PARAGON and then set up Apple's speech-to-text before it could listen. Together that took longer than iOS allows. Now PARAGON listens at once and sets up the speech-to-text while you already speak. Nothing you say is lost: what you say in those first seconds is written down as soon as the speech-to-text is ready.
- **Not tried on a real iPhone yet.** This is the most likely cause, found by reading the code. If a press still fails after **Get ready** shows **Ready**, the message it shows tells me the next step.

## Build 352 · 21 November 2026

**The tidy-up round: many small fixes you will notice every day.** Most of them finish something that build 350 left half done.

### Inbox and places

**New: Home, Work and the places you used before.**
- Before: **Remind me at a place…** on the task menu always started with an empty search. You had to search for your home every time.
- Now: above the search field, a small grey line **Your places** has a row of places you can press at once. **Home** and **Work** come first, if you have set them. Then come the places you already used on tasks, the most used first, at most 8 in all. Press one, then **Save**.
- Set **Home** and **Work** once in Settings › **Home and Work** (right under **Place name**). Press **Set…**, search the address, and press the right answer. **Change…** and **Remove** are there once a place is set. They are kept on this device only, and no contacts are used.

**New: Snooze in File it on the iPhone.**
- Before: on the iPhone, **File it** under a picked Inbox line had no **Snooze**. You had to hold the line to find it.
- Now: the **File it** list ends with a line and **Snooze until…**: **Tomorrow**, **Next Monday** and **Pick a day…**. They are the same as on the line's own menu. With no project or area yet, the list says "No project or area yet" and still offers **Snooze until…**.

**Changed: when every Inbox line is snoozed.**
- Before: the Inbox said **Inbox zero**, as if it were empty.
- Now: it says **All lines are snoozed** and when the first one comes back, for example "1 line comes back on Monday 23 November." or "3 lines are snoozed. The first comes back on Monday 23 November." A full-colour **Bring back** button puts them all back at once. **Inbox zero** is only for an Inbox that is really empty.

**Changed: File N lines remembers the place.**
- Before: filing several lines with **Select** and **File N lines** did not put the place into **Recent**. PARAGON also read the whole notes folder again after every single line.
- Now: the place goes to the top of **Recent**, as when you file one line. The notes folder is read once, at the end, so filing many lines is quicker. After a line that could not be moved, PARAGON reads everything again before the next line, as before.

**Changed: the Inbox's own field adds the place name too.**
- Before: with Settings › **Place name** › **Add the place name** on, only Quick capture added the place.
- Now: a line typed into the capture field at the top of the Inbox also ends with the place, for example "Buy milk — at Malmö". The field is empty again at once, so you can type the next line while PARAGON looks up the place. With the switch off, nothing changes.

**Changed: no dashed borders on the Inbox's four buttons.**
- Before: **Today**, **Tomorrow** and **Pick a date** under a picked line had a dashed grey border when they were not chosen.
- Now: a thin solid grey border. The chosen date is filled in the Inbox colour, as before.

### Tasks and voice

**New: ticking the last small step ticks the task.**
- Before: when you ticked every small step (subtask) of a task, the task itself stayed open. You had to tick it as well.
- Now: when you tick the last open step, the task is ticked too, and PARAGON says "All steps done, so “Pack the car” is done too." This works on a task row in any list and on a box in the note's text. If the task is itself a small step of another task, that one is ticked too when all its steps are done.
- A cancelled step counts as finished, but at least one step must be done. A repeating task gets its next time, as with any tick.
- Unticking a step does not open the task again. Untick the task yourself if you want it open.
- Not yet: a step ticked in Apple Reminders does not tick its task.

**Changed: the name of a voice setting.**
- Before: Settings › Voice › **Check before filing**.
- Now: **Check after filing**. Nothing else changed. The thought was always filed first, so nothing can be lost, and then the card **Check the thought** opens. The new name says what really happens.

**New: German "am 25."**
- Before: in a German recording, "am 25." (with a dot) was not read as a date.
- Now: "am 25.", "zum 25." and "bis zum 25." are the 25th, the next such date (today included). This is only when the voice language is German. "am 25.11" (with the month) is still not read, and "am 25. November" loses the month.

**Changed: Next free time says when a block runs past your working day.**
- Where: on the iPhone, tap an action tile at the top of **Plan** and choose **Next free time**.
- Before: the message was only "Added to your plan at 17:00.", also when the block ran into the evening.
- Now: when the block ends after your working day (Settings › Tasks › **Working day ends**), the message says so: "Added to your plan at 17:00. That is after your working day, which ends at 16:00."
- The block is still placed at the first free time, the same time as before. PARAGON does not refuse it: your working day is only a guide. **Pick a time…** fills in the same start.

**Changed: the Weekly review remembers what you left open.**
- Before (since build 312): every visit started with only the first part that had something to do open. The parts you had opened last time were folded again.
- Now: once you have opened or folded a part yourself, the next visit starts with exactly the parts you left open. If you folded all of them, all stay folded. **Open all** and **Close all** count as a choice too.
- Until you have pressed a heading once, it opens the first part that has something to do, as before. So the first visit after this update still looks like before.

### Looks and words

**Fixed: texts that were cut.**
- Before: a long "Next: …" line on a project row, and the second line of an aspiration or a goal row, ended in "…".
- Now: they wrap to a second line.

**Changed: warnings in the darker orange.**
- Before: four warnings were in Apple's lighter orange: the problem line under **Dictate**, the line "PARAGON may not use the location…" in Settings › **Place name**, the heading **Changed in both places** in the sync report, and the heading **Goals with no aspiration**.
- Now: they use the same darker orange as every other warning.

**Fixed (a guard): the Add a task bar after the keyboard goes.**
- Before: once, on the iPhone, the **Add a task…** bar of a note was seen stuck in the middle of the page, after the keyboard had been up in **Search**.
- Now: when the keyboard goes, PARAGON places the bar again. We never saw it happen a second time, so this is a guard. We cannot know yet if it cures it.

**Changed: hints say what a control does.**
- Before: many small hints and tips started with "Press …", for example "Press to close." or "Press Not today to hide it until tomorrow."
- Now: they say what the control does: "Closes this part.", "Not today hides it until tomorrow.", "Renames this note.", "A day's line opens that day's note." The two picking lines on **Today** now start "Pick marks what matters today." The Mac's sync ring tip now says "A click opens Sync now and the other choices".
- The words about the Action Button still say "press", because that is a real button.

**Changed: overdue is red in the widgets.**
- Before: the widgets drew overdue in orange: "2 over" in **Today's actions**, an overdue date on a line, the **overdue** number in **What is waiting**, and the **Overdue** list in **One list**.
- Now: red, as in the app's task rows.

**Changed: the sync button on the iPhone.**
- Before (since build 312): a tap on the sync button at the top right opened a menu, so **Sync now** took 2 taps.
- Now: a tap syncs at once. Press and hold it for the menu: **Sync now**, **Show me what would change…**, **Last sync report…** and **Sync settings…**. The iPad and the Mac are unchanged.

**New: All recent notes on the iPhone.**
- Before: **Browse** showed only the 5 notes you opened last. The whole list and its **Clear** were on the Mac only.
- Now: under those 5 notes, a row **All recent notes**, with the number at the right, opens the whole list (up to 40, newest first). **Clear** at the top right empties it.

### Signs: one sign, one meaning

A ring means the state of a task. A dot means which part or which calendar. Some places used them for other things. They do not any more.

- **Today in the month grid.** Before: today's date had a ring round it. Now: the date is bold with a short line under it. The day you chose still has a filled circle.
- **Copying your notes.** Before: a step not reached yet had an empty ring. Now: a short grey dash.
- **Safety.** Before: an amber dot on the Settings gear, in front of each Safety line that needs a look, and in front of the Mac's Safety line at the foot of the sidebar. Now: a small amber badge with a white **!**, in the same places.
- **The focus timer.** Before: an orange dot in the bar at the foot, on the **Now** line on **Today** and in the Mac's menu bar. Now: the timer's own mark, orange while it runs and grey while it is paused. In the Mac's menu bar, while paused, the pause sign is shown as before.
- **The now line.** Before: it started with a dot. Now: it starts with a short upright notch, in the same colour. This is in **Plan**, in the Calendar's day and in the **Today's plan** widget.
- **The month grid above a day in Calendar.** Before: small dots under a day. Now: short bars. Tasks due are in the colour of the text, red when one is overdue. Calendar events are in the Calendar's purple. A day with a daily note has a grey bar.
- **Calendar › Month.** Before: a purple dot under a day that has a daily note and nothing due or done. Now: a short purple bar.
- **The Map.** Before: the box you drag over and the area you sweep while arranging were drawn in the accent colour you chose for your Mac (yours is orange). Now: the box you drag over is outlined in its own colour, and the area you sweep is in the Map's gold.
- **Events and tasks in the month grid.** Before: the dot for events was in the accent colour too, and the dot for tasks due was in Today's purple, so the two could look alike. Now: events are in the Calendar's purple and tasks due are in the colour of the text (red when one is overdue), as above.

**Not in this build.** Number words in a recording ("three") are still not read; this was left out on purpose. New colours, so that orange means only "needs a look", come in a later build, after you have chosen them.

## Build 351 · 21 November 2026

**The Health line is here (iPhone and iPad).** Build 350 had to leave it out, because Apple had not yet allowed PARAGON to read Health. You switched that on, so it is in now.

- **New: a Health line in the daily note.** Settings › **Health** › **Health line in the daily note**, off at start. When you turn it on, Health asks to read your steps and workouts. PARAGON then writes one line under **Health** in today's daily note, like "Steps 8,412 · Walk 35 min", when you open the app (at most every 30 minutes).
- PARAGON only reads Health. It never writes to Health.
- Nothing is written on a day without steps or a workout.
- If you already wrote your own text under a **Health** heading in a daily note, PARAGON leaves it alone and writes nothing there.
- **Permission:** Health asks only when you turn the switch on, never when the app starts.

## Build 350 · 20 November 2026

**Your 36 picks: voice notes that understand you, a faster Inbox, and more.** Many small things in one build, in five groups. Everything new is off or quiet until you use it, and a permission is asked only when you first use the part that needs it.

### Voice notes

**New: dates and times you say.**
- Before: a spoken task was just words.
- Now: "today", "tomorrow" and "the day after tomorrow" become a date on the task. So do a weekday after a word ("on Friday", "next Monday", German "am Freitag", Swedish "på måndag") and a day of the month ("the 25th", "den 25:e", "am 25ten"). The day words are taken out of the task's title. In the note's **Tasks** the date is written like "(due 2026-11-27 15:00)".
- A time: "at 3", "at 3:30", "at 3 pm", "um 15 Uhr", "klockan 15". Without am or pm, PARAGON takes the next 3:00 or 15:00 that is still to come. With a day in the future, 1 to 6 means the afternoon and 7 to 11 the morning.
- "Remind me", "erinnere mich" and "påminn mig" make a task, without the word "task".
- A bare weekday like "about Saturday" stays words. German "am 25." (with a dot) and number words like "three" are not understood yet.

**New: more spoken words that do something.**
- **Tag.** A sentence that starts "tag" (Swedish "tagga") and one word gives the note that tag. "Tag garden." adds the tag garden. German "Tag" as a noun at the start of a sentence can be taken for it by mistake.
- **Idea.** A sentence that starts "idea" ("Idee", "idé") is also listed under a new part, **Ideas**, between **Tasks** and **Full text**.
- **Title.** "Title …" (German "Titel", up to 8 words) at the very start of the recording becomes the note's title. It wins over the one the phone would make.
- **Stop recording.** Say "stop recording" (German "Aufnahme beenden", Swedish "stoppa inspelningen") at the end and it stops and files by itself. The words are taken out of the text.

**New: Pause and Mark on the Lock Screen card.**
- **Pause** stops the clock and the microphone. The heading says "Paused · Inbox" (or "Paused · Today's note") and the dot is pale instead of red. The button then says **Go on**. The paused time is not counted in the length of the note. The 30-minute limit still counts the pauses.
- If the microphone cannot start again, the card says "Could not go on. Press Stop to keep what you said."
- **Mark** (words only) marks an important moment. The card says "N marked". The sentence you were saying is shown in bold in **Full text** and listed under a new part, **Marked**.

**New: Check before filing.**
- Settings › Voice › **Check before filing**, on at start.
- The thought is filed at once, as before, so nothing can be lost. When PARAGON is in front, a card **Check the thought** opens right after. It shows "Recorded 0:42 · saved to the Inbox", the title, the summary and every task with a switch.
- Switch a task off and it is taken out of the Inbox (or today's note) and out of the note's **Tasks**. **Save** keeps your changes (a new title renames the note, and links follow). **Cancel** keeps it as filed.
- **Throw it away** is on the card too. If PARAGON was not in front when you stopped, the card comes the next time you open PARAGON.

**New: Throw it away.**
- Moves the newest thought of this device to **Deleted**, where it stays 30 days. Its open tasks and its line leave the Inbox or today's note. A task you already ticked stays, and the message says so. It asks "Throw away this thought?" first.
- Reminders of thrown-away tasks go at the next sync, not at once.

**New: the Voice notes page.**
- A new row **Voice notes** with a microphone mark: under **Look back** on the Mac, in **Browse › Plan** on the iPhone.
- It lists every note tagged voice, newest first: the title, the day, time and length, and the start of the summary. A search field, **Find a voice note**. Press a row to open the note.
- A **More** menu on each row (and the right-click or hold menu): **Read aloud**, **Write it up again** (iPhone and iPad) and **Throw it away** (newest only).
- Empty: "No voice notes yet".

**New: Write it up again.** It reads the **Full text** of a voice note and makes the summary again. New tasks are added to the note and the Inbox. Nothing is taken out. A new title renames the note. It needs iOS 26 and Apple Intelligence; if the phone takes too long it says so and changes nothing.

**New: Read the summary aloud.** Settings › Voice › **Read the summary aloud**, off at start. After filing, the phone says the title, the summary and the number of tasks, in the language of the recording. **Read aloud** on a voice note row speaks that note; press again to stop.

**New: Headings in long recordings.** A recording of 4 minutes or more, or over 600 words, gets short headings in **Full text**. The text itself is never changed. If Apple Intelligence is off or slow, you get plain text.

**New: Summary in English.** Settings › Voice › **Summary in English**. Shown only when you record in Swedish. The title, summary and tasks are written in English; the full text stays as you said it.

**New: Names become links.** The first time a project, area, resource or goal name (4 letters or more) is in the summary or the full text, it becomes a link to that note.

**New: Words it mishears.** Settings › Voice › **Words it mishears** opens a page where you add names and odd words, and how they are often heard wrong. PARAGON listens for them and puts them right in the text. Swipe a row to remove it.

### Capture and the Inbox

**New: Dictate.** A chip **Dictate** under the Quick capture field (iPhone, iPad and Mac). The spoken words appear in the field as you say them. The chip turns to **Stop**. It asks for speech and microphone permission the first time, and works on the device only. It stops when you press **Save**.

**New: Scan a list.** A chip **Scan a list** (iPhone and iPad, only where there is a camera). It reads a paper list. You see every line, take away the wrong ones, and press **Add N tasks**. Each line becomes its own capture.

**New: Paste many lines.** Paste two lines or more and PARAGON asks **Make 5 tasks?** with **One task each** and **Keep as one**.

**New: a warning about the same line twice.** Under the field, "Already in the Inbox" shows while your words match an open Inbox line. Saving still works.

**New: Snooze an Inbox line.** Line menu › **Snooze until…**: **Tomorrow**, **Next Monday** or **Pick a day…**. The line leaves the Inbox and the Inbox count, and comes back on that day. The last row of the list says "N lines are snoozed" with **Bring back**.

**New: Select, then File N lines.** **Select** above the Inbox list (with two lines or more). Pick lines with their round buttons, then **File N lines** and choose a place. The bar says "N picked" and has **All**, **None** and **Cancel**. Message: "Moved 3 lines to Health."

**New: the place name.** Settings › **Place name** › **Add the place name**, off at start. A capture from Quick capture then ends "— at Malmö". PARAGON looks once, when you save. If there is no permission or no answer in time, the line is saved as you typed it. The Inbox's own field, Siri, Share and the widget do not add a place.

**New: Capture and Record a Thought in Control Center.** Two buttons for the Control Center and the Lock Screen (iOS 18 or newer): **Capture** and **Record a Thought**. They open PARAGON, so the phone must be unlocked (Apple's rule). The Action Button is still the way to record with a locked phone.

### Tasks and pages

**New: small steps.** A task with subtasks shows a pie in its round tick button and "2/4" after the title. The pie fills as you tick subtasks. The circle still ticks the whole task. Cancelled subtasks do not count.

**New: Energy.** Task menu › **Energy**: **Easy**, **Medium**, **Hard** or **None**. In **All actions** a new row **Energy** has boxes for them. The tags #easy, #medium and #hard can no longer be renamed or removed in Tags, because the boxes depend on them.

**New: Moved N times.** A task you move to a later day again and again is counted. At 5 moves the row says "Moved 5 times" and its menu starts with **Do it now**, **Split it** and **Drop it**. The count starts again after Do it now or Split it.

**New: Remind me at a place.** Task menu › **Remind me at a place…**: search a place, choose **Arriving** or **Leaving**, **Save**. Apple Reminders rings when you get there. The task must be in a note that syncs with Reminders. A pin mark and the place name show on the row. **Take place off** removes it.

**New: Your year.** In **Done**, the button **Your year** opens one page: goals and projects you finished that year, tasks done by month, the busiest month. ‹ and › change the year. **Share as PDF** makes a one-page PDF. Only things with a day written (an ending day, a done day) are counted.

**New: An older Resource on Today.** A small card **From your Resources** shows one Resource note that is at least 30 days old, with **Open** and **Not today**. It is the same all day. Settings › Tasks › **Show an older Resource on Today**, on at start.

**New: a project as a PDF.** Share › **As PDF** for a project now has a grey line under the title: status, goal, area, deadline and tasks done.

**Waiting for.** Nothing new: it has been complete since build 279.

### People and places

**New: Person.** Task menu › **Person…** and, at the top of a note, **Person…**. Choose a name from Contacts (iPhone and iPad: Apple's picker, no permission; Mac: **Search Contacts** asks for Contacts) or type one. A task has one person, a note can have several. The row shows the person with a person mark.
- **The People page.** In **Tags**, a switch **Tags | People**. Each person has a heading with "1 open · 1 done · 1 note", and under it their notes and open tasks. Empty: "No people yet".

**Not yet: the Health line in the daily note.** It is built, but Apple must first allow PARAGON to read Health. It comes in a later build.

### Which permission, and when
- **Microphone and speech:** the first time you record a thought or press **Dictate**.
- **Camera:** the first time you press **Scan a list** (or take a photo).
- **Location:** when you turn on **Add the place name**.
- **Contacts:** when you press **Search Contacts** on the Mac.
- **Places for reminders** need none.

### Fixed and changed
- Every way to move a task to a later day counts towards "Moved N times": the date window, the swipe to tomorrow and the two **Overdue** buttons on Today. **Undo** of a move takes one off again. Moving to an earlier day, or setting a first date, does not count.
- In **All actions**, #easy, #medium and #hard are no longer shown as tags in the **Tags** row. They have their own **Energy** row.
- The Inbox count, the start screen, the widget and the Weekly review's Inbox number do not count snoozed lines.
- A line with a place or a person in the task keeps it when synced. A place mark that cannot be read is kept as written.

**Signs in this app.** New lines for the pin, the person mark, the pie in the tick circle, "Moved N times", snooze, Energy, the microphone on **Voice notes**, and **Pause** and **Mark** on the Lock Screen card.

**Unchanged.** Everything of builds 348 and 349, and every way to record a thought.

## Build 349 · 20 November 2026

**Record a thought can now go straight into today's note, and you can say "task".** Your two picks for "Record a thought".

**New: a second button on the recording card.**
- Before (build 348): while a thought was recording, the Lock Screen card and the Dynamic Island had one button, the red **Stop**. Everything was filed in the Inbox.
- Now: the card has **two** buttons. The red **Stop** files where the heading says. The second button stops the recording and files it to the other place: **Today** (Today's purple colour, the sun mark) when the recording is meant for the Inbox, **Inbox** (green, the tray mark) when it is meant for today's note.
- **The heading says where it goes.** "Listening · Inbox" or "Listening · Today's note", with the red dot and the running time as before.
- **Why a button and not a long press on the Action Button.** Apple's Action Button sends only one kind of press, so the choice is on the Lock Screen instead (your choice).

**New: filing into today's note.**
- **The note.** It still goes to Resources as before, with the title, the summary, the tasks and the full text.
- **The tasks.** They become open tasks in today's daily note, under **Tasks**, so they count on **Today**.
- **The note line.** The line "[[Title]] — voice note, 0:42" goes under **Notes** in today's daily note.
- **The Inbox.** Nothing goes into the Inbox.
- **A summary that comes late.** When the phone was locked and the summary arrives later, its new tasks go into that same day's note (the day you recorded), not into the Inbox.
- **The finished card.** It says "Saved to today's note" with the sun mark. When it was filed to the Inbox it says "Saved to Inbox" with the tray mark, as before.

**New: the action Record into Today's Note.**
- **Where it is.** In the **Shortcuts** app under PARAGON and with Siri. Say "Record into today's note in PARAGON" or "Today's note recording in PARAGON".
- **The Action Button.** You can set the Action Button to it instead of **Record a Thought**: iPhone Settings app › Action Button › Shortcut › PARAGON › Record into Today's Note.
- **Press again** and it stops, filing into today's note.
- **iPhone only.** Same as Record a Thought: iOS 26 or newer, not offered on the Mac.
- **Siri and Shortcuts.** PARAGON now has 8 actions on the iPhone and the iPad (before 7); the Mac still has 6.

**New: say "task".**
- **How.** A sentence that starts with the word "task" becomes a task, without that word. Also "new task", in German "Aufgabe" and "neue Aufgabe", in Swedish "uppgift" and "ny uppgift". "Task: call Anna about Saturday." becomes the task "Call Anna about Saturday".
- **The word alone.** When you say the word on its own ("Task. Order screws."), the next sentence is the task.
- **Only at the start of a sentence.** "This task is hard" is not a task.
- **Length.** A spoken task has at most 25 words.
- **Always filed.** These tasks are saved even without Apple Intelligence and even when the summary comes late.
- **Order.** They come first in the list. The tasks the AI finds that say the same thing (or less) are left out, so nothing appears twice.
- **While you record.** Once one is caught, the Lock Screen card shows "1 task heard" (or "N tasks heard") in front of the live words.

**Signs in this app.** New lines: the second button on the Lock Screen card (sun = into today's note, tray = into the Inbox), the sun mark on "Saved to today's note", and "N tasks heard".

**Unchanged.** Everything of build 348: the first press, the Stop button, the 30-minute limit, the note's parts, the 20-second wait while locked, "Nothing heard — nothing saved", and Voice language in Settings.

## Build 348 · 20 November 2026

**"Record a thought": press the Action Button, speak, and PARAGON writes it up.** One new thing, like a voice note-taker, but with your iPhone.

**New: the action Record a Thought.**
- **Where it is.** In the **Shortcuts** app under PARAGON, with Siri, and on the **Action Button** (iPhone 15 Pro or newer). Say "Record a thought in PARAGON", "Record in PARAGON" or "Voice note in PARAGON". To put it on the Action Button: Settings app › Action Button › Shortcut › PARAGON › Record a Thought.
- **First press: it records.** Recording starts at once, also with the phone locked. The phone gives a short tap so you know. **Second press** (or the red **Stop** button on the Lock Screen): it stops.
- **While you record.** The Lock Screen shows a card (a Live Activity) with a red dot, the word "Listening" and the time running, for example 0:42, and under them the last words you said, live, as you speak. The Dynamic Island shows a red dot and the time. Open it and you see the live words and **Stop**.
- **After you stop.** The card says "Writing it up…", then "Saved to Inbox" with the Inbox tray mark, the title and "N tasks found". It goes away after a few minutes.
- **A new note in Resources.** It has the title the phone made and the tag #voice. It has three parts: "## Summary" (two or three sentences), "## Tasks" (the tasks it found, as plain list lines) and "## Full text" (everything you said). It also has the day, the time and the length of the recording.
- **Lines in the Inbox.** Every task found is its own open task line. Under Notes there is one line that links to the new note, for example "[[Drawer screws and Saturday]] — voice note, 0:42". The note line shows the note's title, with "voice note, 0:42" under it in grey, and an **Open** button that opens the note (no **Make task** on this line). The tasks you file like any Inbox line.
- **Who does the work.** The title, the summary and the tasks come from Apple's own on-device AI (Apple Intelligence). Turning speech into text is Apple's own too. All of it happens on the phone: it is free, private and works without internet. The first recording in a language may need to fetch Apple's speech model once; the card then says "Getting the speech model ready…".
- **When the phone is locked.** The iPhone slows Apple's AI down while it is locked. If the summary is not ready after 20 seconds, the words are saved at once anyway, with the first words as the title, and the note says "The summary is still being written. PARAGON adds it the next time it opens." The next time you open PARAGON, the summary goes into the note and the tasks into the Inbox. Nothing you said waits or gets lost.
- **Without Apple Intelligence** (it is turned off, or the iPhone is older). The text is still saved. The title is the first words. No summary and no tasks are made, and the note says so in one line.
- **If nothing could be heard.** Nothing is saved. The card says "Nothing heard — nothing saved".
- **Longest recording: 30 minutes.** Then it stops and saves by itself.
- **Settings › Voice.** New row **Voice language**: "Phone's language" (the default), English, Deutsch or Svenska. One line under it: "The language you speak when you record a thought."
- **Where it works.** iPhone and iPad, with iOS 26 or newer. On the Mac the action is not offered. On an older phone Siri says "Record a thought needs iOS 26 or newer."
- **Permission.** The first time, iOS asks to use the microphone and speech recognition. Press Allow.
- **Siri and Shortcuts.** PARAGON now has 7 actions, before 6.
- **Signs in this app.** Four new lines: the red dot on the Lock Screen and in the Dynamic Island (recording), the Inbox tray on that card (saved), **Open** on an Inbox note line, and the microphone mark on the Shortcut tile.

**Unchanged.** Everything of build 347.

## Build 347 · 20 November 2026

**"What is next?" is now PARAGON's own card with two big tiles.** After your pick of option 3 from the four pictures.

**Changed: the question when a project ends.**
- Before (build 346): Apple's standard question box. On the iPhone it floated as a small bubble with grey buttons "Add a project…", "Mark the goal done" and a "Not now" line; the goal's name was small grey text.
- Now: a card in the middle of the screen over a dimmed page, on iPhone, iPad and Mac. Heading **What is next?**, under it "for" and the goal's name in goal gold. Two big tiles side by side: **New project** (green, the project flag in a full green circle, small words "keep going") and **Goal reached** (gold, the goal target in a full gold circle, small words "mark it done"). Under them a **Not now** text button. A tap on the dimmed page, or Escape on the Mac, is also Not now.
- **New project** opens New Note already set to a project serving this goal, as before. **Goal reached** marks the goal Done with today's ended day, as before.
- **One tile.** **Goal reached** shows only when the project was marked Done and the goal is not an aspiration (the same rule as before). Then **New project** fills the whole width alone.
- **An aspiration (a life goal).** Heading **What is next?**, "for" and the aspiration's name, and one tile, **New goal** (the goal target in gold, "keep going"), which opens New Note set to a goal serving that aspiration. Before: the buttons were "Add a goal…" and "Not now".
- **Signs in this app.** One new line: the two tiles.

**Unchanged.** When the question is asked, what the buttons do, and everything else of build 346.

## Build 346 · 20 November 2026

**Everything lines up, the start screen is calmer, and the calendar buttons on Today are readable.** After your picture of a task row whose circle sat above its words.

**Fixed: marks beside words.**
- **Task circles.** Before (build 345): the circle in front of a task stood on the bottom line of the words, so it sat about 5 points above the middle of the first line (in the Tasks card, in a note's text, on Today, in the Inbox and in All actions). Now: the middle of the circle is on the middle of the first line, also when the task wraps onto two or three lines.
- **Every drawn mark beside words.** The same fault was in about a dozen more places: the arrow and the badge in front of a group heading on Projects, the goal badge on Goals, the marks on Done, in Settings, in the weekly look and in the goal choices. Now every mark beside words sits on the middle of the first line, everywhere in the app.
- **Project rows.** Before: a project with an icon started its name 28 points further right than a project with only a dot, and the dot sat about 4 points high. Now: the dot stands in the same 30-point column as an icon, so every project name starts at one place down the list, and the dot is on the middle of the name's line.
- **A goal heading that starts with an emoji.** Before: "🌳 Keep living (curious, …)" on two lines put its second line under the emoji. Now: the emoji stands on its own and the second line starts under "Keep".
- **The List view of Projects.** Before: the column heading "Project" stood above the dots, 15 points left of the names. Now: it starts where the names start.
- **The chips in a project's panel.** Before: "Active" was smaller than "In area…", "Set a deadline…" and "Tags…" beside it. Now: all chips have the same text size and the same height.
- **Side edges.** The switch on All actions, the capture line in the Inbox and the rows in the Plan tray now start on the same edge as the rows under them (16 points); they were 6, 4 and 4 points off. The "Settings block" arrow in a note now stands under the arrows of the cards above it (it was 14 points further left).
- **"##" on its own line.** Before: in the read view, a heading you had begun but not written ("##") showed as the two signs. Now: it shows nothing until it has words.

**Changed: the start screen.**
- Before: "Friday 2026-11-20" on one line, "Nothing due today · Inbox empty" on one line, "Tap to start" and the version at the foot.
- Now: **Friday** on its own line and **2026-11-20** under it; then two lines, each with its mark: the calendar mark and "Nothing due today" (or "3 due today"), and the Inbox tray and "Inbox empty" (or "1 in the Inbox"). The two marks stand one above the other and the words start at one place. No "Tap to start" and no version: a tap, a click or any key still starts, as before; the version is in Settings › About and at the foot of the sidebar. The same on iPhone, iPad and Mac.

**Fixed: readability on Today.**
- **The button at the right end of a calendar event.** Before: it was drawn in the calendar's own colour, so a yellow calendar gave a pale yellow arrow on a pale yellow ring, hard to see on Today's lilac card. Now: a white round button (black at night) with the arrow in the text colour, readable for every calendar. The calendar's colour stays on the dot in front of the event, which now has a thin edge so a pale colour still shows.

**Unchanged.** What every button does, and everything else of build 345.

## Build 345 · 20 November 2026

**The List shows only the projects that need a next action, and a Board card shows its 8 weeks when the pointer rests on it.** Two new things you asked for.

**New.**
- **"N need a next action" button in the List.** Before (build 344): the List showed every running project and every project on hold, and you had to read the **Next** column to find the ones with no next task. Now: above the column headings sits a small button with the dashed ring (dashed means "not set yet", the same mark as "No next action" in the project rows) and the words, for example, "5 need a next action". The number is how many running projects have no next task: all their tasks are finished, they only wait for somebody, or they have no tasks yet. Press it and the List shows only those 5 projects. The button turns full project green with white words and says "Showing 5 that need a next action · Show all". Press it again and the List shows all projects again.
- **When it is not shown.** When no running project needs a next action, the button is not shown. Projects on hold are never counted.
- **Not remembered.** The filter is not kept. The List always opens showing all projects, on every device.
- **8-week bars on a Board card.** Before: a Board card showed only its words. Now: on the Mac (and on an iPad with a pointer), when the pointer rests on a card, the card shows the project's 8-week bars under its words, and the words "Finished in 8 weeks: N". The bars are the same small green bars as in the **By goal** rows: tasks finished in each of the last 8 weeks, newest on the right; a grey stub is a week with nothing finished. When the pointer leaves the card, they go away. A project with no finished task that has a date shows "Nothing finished in 8 weeks" instead.
- **Signs in this app.** One new line: the dashed ring button above the List.

**Changed.**
- **The iPhone.** There is no pointer on the iPhone, so the Board cards look as before. The button in the List is there on every device.

**Unchanged.** The four views and the switch, the List's columns and sorting, the Board's columns and dragging, the Cards, the rows of **By goal**, and everything else of build 344.

## Build 344 · 20 November 2026

**The Projects page now has four views, and every project row is the same height.** One new thing, called **Projects: four views**, and a change to the rows after your notes on a screenshot.

**New.**
- **A switch with four parts.** Before (build 343): the Projects page had one view, the list grouped under aspirations and goals. Now: a switch at the top of the page with four parts, each with a hand-drawn mark and a word: **By goal** (the goal target), **List** (three rows), **Board** (three columns) and **Cards** (two cards). The chosen part is full project green with white words; the other parts are plain. On the Mac the switch sits in the top bar, and Command-Option-1 to 4 choose the four parts. On the iPhone it is a strip under the title. PARAGON remembers the last view you used, on each device separately: the Mac and the iPhone can show different views.
- **By goal.** This is the page as before: projects grouped under aspirations and goals, with **Done**, **Missed** and **Dropped** at the bottom.
- **List.** Every running project and every project on hold, one line each, with five columns: **Project**, **Goal**, **State**, **Next** and **Deadline**. It opens sorted "needs a look first": first the projects with a late date (an overdue task, a deadline that has passed, or a deadline after its goal's date); then running projects with no next action; then running projects with a next action; then projects on hold. Inside each of these four groups, the project with the soonest deadline is first, then your own order. Click a column heading to sort by that column; click it again to turn the order round. Click a line to open the project. Right-click gives the same menu as before. Done, missed and dropped projects are not in the List. They stay in **By goal** and in the **Done** column of the Board.
- **Board.** Four columns side by side: **Needs a look**, **Running**, **On hold** and **Done**. **Needs a look** holds running projects with a late date, by the same rule as the orange "needs a look" count at the top of the page. Drag a card onto **Running**, **On hold** or **Done** to change the project's state. **Done** records the day the project ended, the same as **Mark done**. **Needs a look** is not a place to drop a card: a project comes there by its dates. Missed and dropped projects are not on the Board.
- **Cards.** A grid of larger boxes, one for each running or on-hold project. A box shows the project's icon, its name, a progress bar with the words "5 of 8", its deadline with the days left (red when the deadline has passed on a running project), and the goal it serves. Click a box to open the project.

**Changed. Marks in the project rows (By goal).**
- Before: the grey line under a project's name was plain words. Now: each piece of information has a small hand-drawn mark before it, and each mark means what it already means elsewhere in PARAGON. The number of tasks has the ticked list. The next task has the ring (an open task). "All N finished" has the ticked ring. "No next action" has the dashed ring (dashed means "not set yet"). When every task waits for somebody, the hourglass. How long the next task takes has the plain clock, its date the calendar. The project's deadline has the pennant. A date that has passed, or a deadline after its goal, has the warning triangle. The goal has the target. "Ended …" has the flag on a finish line.
- The new marks are listed in **Signs in this app** in How it works.

**Fixed.**
- **Rows of different height.** Before: a row with a coloured icon square was taller than a row with a dot, because the 30-point square hung above the name. Now: every row is the same height.
- **"On hold" and the bars at the far edge.** Before: on a wide window, the word "On hold" and the 8-week bars sat at the far right edge of the window, a long way from the words. Now: on a wide window a row stops at a reading width of 680 points, so they sit a short way from the words. They are stacked as before.

**Unchanged.** Right-click and press-and-hold menus, dragging a project inside its group, dropping a task onto a project, Search, and the count beside **Projects** in the sidebar. Everything else of build 343.

## Build 343 · 20 November 2026

**A Resource can now carry a link to a Google notebook, and send its note to it.** One new thing, called **Notebook**.

**New.**
- **A notebook link on a note.** Before (build 342): a note could not point to a notebook in NotebookLM or in the Gemini app (Google shows the same notebooks there as "notebooks in Gemini"). Now: a note can carry one extra line in its settings block (the `---` block at the top): `notebook: https://notebooklm.google.com/notebook/…`. Only addresses on notebooklm.google.com or gemini.google.com are accepted, and only with https. If you leave "https://" out, PARAGON adds it. Anything else is refused with this message: "That is not a notebook address. Copy the link from the notebook's Share button in NotebookLM or Gemini. It starts with notebooklm.google.com or gemini.google.com."
- **The Notebook menu.** Before: nothing. Now: a **Notebook** menu with a new hand-drawn mark (a notebook with rings on its left edge, so it is not mistaken for the chain link of Linked notes) and the word "Notebook". On the Mac and the iPad it sits in the note's toolbar, beside **Share…**. On the iPhone it is inside the note's **⋯ More** menu, as a sub-menu called **Notebook**. It shows on every Resource note. It also shows on any other note that already has a notebook link, so a Resource you moved to the Archive keeps its way to the notebook.
- **Marks in the menu.** **Open notebook** has the open-link arrow, **Send to notebook** the share mark, **Link a notebook…** and **Change notebook link…** the pencil, and **Remove notebook link** the minus.
- **Open notebook.** Shown only when the note has a link. It opens the notebook in NotebookLM, or in the web browser.
- **Send to notebook.** On the iPhone and the iPad, PARAGON makes a PDF copy of the note (the same PDF as **Share… › As PDF**) and opens the share list. You pick NotebookLM there and choose the notebook. The NotebookLM app must be on the phone. On the Mac there is no NotebookLM app, so PARAGON copies the note as plain text (no settings block and no hidden task codes, the same as **Share… › As plain text**) and opens the linked notebook in the web browser. If the note has no link yet, it opens notebooklm.google.com, your list of notebooks. A message says: "Note copied. In the notebook, choose Add source, then Copied text, and paste." The note itself is never changed.
- **Link a notebook… / Change notebook link….** The first one shows when the note has no link, the second when it has one. Both open a small window with one field, "Notebook address", and the buttons **Cancel** and **Save**. If the clipboard already holds a notebook address, the field is filled with it. On the Mac, Escape is Cancel.
- **Remove notebook link.** Shown only when the note has a link. It removes the `notebook:` line. Nothing else in the note changes.
- **Why only this.** Google gives other apps no way to read a notebook, ask it a question, or add a source to it. So PARAGON does the two things it can: it keeps the link, and it hands over a copy of the note.

**Rules.**
- Setting the same link again saves nothing.
- Other lines of the settings block, and the text of the note, are never touched.

**Unchanged.** **Share…** is as before: **As PDF**, **As plain text** and **The file itself** work the same. Everything else of build 342.

**Seen / not seen.**
- **Seen:** PARAGON builds on the Mac and the iPhone; the data tests pass. On the iPhone (simulator): the **Notebook** item in the ⋯ menu, **Link a notebook…** with its field, **Save**, then **Open notebook**, **Change notebook link…** and **Remove notebook link** showing, and **Send to notebook** opening the share list with "Packing list.pdf".
- **Not seen:** NotebookLM taking the note on a real iPhone (the simulator has no NotebookLM app); the Mac's Send to notebook opening the browser.

**Tests.** One new data test file (NotebookLinkTests): which addresses are accepted and which are refused, "https://" added when missing, the link read from the note, the link set and removed, the same link saving nothing, and which notes offer the menu.

## Build 342 · 20 November 2026

**The Inbox alarm is fixed: two devices no longer quarrel about a task code.** One fix, and nothing new on screen.

**Fixed.**
- **A false "changed on two devices" alarm (the main fix).** Every task line can carry a small hidden code at its end (the `^t…` that links the task to its reminder). Before (build 341): when the Mac and the iPhone synced with Reminders in the same minute and both found tasks that had no code yet, each device picked its own random code. Both saved a different line, iCloud saw two versions of the note, and PARAGON said "Something went wrong — "Inbox" was changed on two devices at the same time" and saved "(conflict …)" copies, although nothing real had changed. A real case on 20 November 2026 between 09:27 and 09:33: four Inbox copies, nothing lost. Now: the code is worked out from the note's place and the task's own words, so every device gives the same task the same code. Both write the very same line, and iCloud has nothing to quarrel about. On top of that, PARAGON no longer raises the alarm or makes a copy for a version that says exactly the same thing as the note.
- **Tasks that come in new from Reminders.** The same rule now applies when a reminder arrives as a new task line: every device gives it the same code.
- **Two tasks with the same words.** If two tasks in one note would get the same code, the second one steps on to the next free code, the same way on every device, so they never share one.

**Unchanged.**
- **A real clash is still told.** If you really type different words into the same line on two devices, you still get the alarm and the "(conflict …)" copy, as before. Tasks that already have a code keep it.
- Everything else of build 341.

**Seen / not seen.**
- **Seen:** the data tests; PARAGON builds on the Mac and starts and settles (launch check).
- **Not seen:** two real devices syncing in the same minute.

**Tests.** One new data test (SteadyIDTests): the same task gets the same code on every device, different tasks get different codes, and a code already in use is stepped past the same way everywhere. The Reminders sync and task tests (34) still pass.

## Build 341 · 19 November 2026

**A task done on a Seedboard board is ticked here too.** One new thing, asked for in AMS Seedboard 0.11.

**New.**
- **Done in Seedboard ticks the task in PARAGON.** Before (build 340): when you sent a Seedboard timeline to PARAGON as a project, its bars and milestones became tasks here, and ticking a task here showed it done on the board, but marking a bar Done on the board changed nothing here. Now: Seedboard 0.11 leaves a small "done" line in the same waiting list it already uses for to-dos, and PARAGON reads it when it files the waiting lines (when the notes open, and on the Mac whenever PARAGON comes to the front). PARAGON then ticks the ONE open task with exactly those words in the place Seedboard sent it to (the Inbox, or the project or note made from the board), the same way you tick it yourself: `- [x] words @done(day)`.
- **It never guesses.** If no open task has those words, if two tasks have them, if it is ticked already, or if the note is gone, PARAGON changes nothing and creates nothing; the line is simply dropped. Unticking on the board does nothing here. A note still arriving from iCloud keeps the line for the next time.

**Unchanged.** Everything else of build 340. An older PARAGON (340) skips such a line safely: it is never filed as a new Inbox task.

**Seen / not seen.**
- **Seen:** the data test below; PARAGON builds on the Mac and starts and settles (launch check).
- **Not seen:** a real board marked Done reaching your real notes, and a real iPhone or iPad.

**Tests.** One new data test (`SeedboardDoneTests`): ticks the one match in the Inbox and in a note, leaves 0 or 2 matches alone, a missing note alone, skips an unknown kind, and the line reads back as written.

## Build 340 · 18 November 2026

**Lines sent to PARAGON now reach the Inbox the moment you switch to it.** One fix, and one small change that shows nothing on screen.

**Fixed.**
- **Waiting lines were filed too late (the main fix).** Lines sent to PARAGON from the Share sheet, from Shortcuts, and from the new app AMS Seedboard (**Send to PARAGON › to-dos into the Inbox**) wait in a small list beside PARAGON until PARAGON files them into their note, usually the Inbox. Before (build 339): PARAGON looked at that list only when its window first appeared and when it came back from the background. On the Mac, with the notes in PARAGON's own iCloud folder, the notes open a moment after the window appears, so that first look found no notes open and filed nothing. And on the Mac, clicking PARAGON again after another app does not count as coming back, so the lines kept waiting until you hid the window (⌘H) or minimised it and brought it back. A real case on 18 November: three to-dos sent from Seedboard did not show in the Inbox. Now: PARAGON files the waiting lines as soon as the notes folder has opened, on every device. On the Mac it also files them every time PARAGON comes to the front: a click on it, ⌘-Tab, or the Dock. So a to-do sent from Seedboard appears in the Inbox the moment you switch to PARAGON.
- **iPhone and iPad.** The gap at start-up was the same there and is fixed the same way. Switching between apps there already worked.

**Changed.**
- **A format number for AMS Deck Mate (small).** The small summary file that PARAGON writes for its widgets, and that the Stream Deck app AMS Deck Mate reads, now carries a format number, 1. If PARAGON ever renames something Deck Mate reads, the number goes up and Deck Mate says "Update Deck Mate" instead of showing wrong numbers. Nothing changes on screen.

**Unchanged.** Everything else of build 339.

**Seen / not seen.**
- **Seen:** on the Mac with build 339, hiding PARAGON and showing it again filed the three waiting Seedboard to-dos into the Inbox, so the filing itself works; build 340 only adds the two moments when it happens. PARAGON starts and settles (launch check). The format number is checked by a data test (see Tests).
- **Not seen:** the new moments themselves (notes opening, switching to PARAGON on the Mac) with a real line waiting, and a real iPhone or iPad.

**Tests.** One new data test (`WidgetSnapshotTests`): the summary file says format 1, and an older file without the number still reads.

## Build 339 · 18 November 2026

**A link to another app opens while you write.** One change, and it is only about links in a note that look like `[words](address)`.

**Changed.**
- **Opening a link while you write (the main change).** Before (build 338): an ordinary link in a note, written `[words](address)`, could only be pressed in the note's reading view. While you were writing, only `[[links]]` to other notes opened (on the Mac, hold ⌘ and click). Now, on the Mac: hold ⌘ and click any such link, anywhere on it, and it opens: a web page in the browser, a mail address in Mail, a link to another app in that app. A plain click still only puts the cursor where you clicked, so a link never gets in the way of writing. On the iPhone and iPad: one tap on the words of a link that opens another app opens that app.
- **How it looks.** The link's words take the note's colour, like a `[[link]]`, on every device; on the Mac the pointer also turns into a hand over them. Before, they looked like ordinary text.
- **The web on the iPhone and iPad stays as it was.** A tap on the words of a link to the web still puts the writing cursor there, so nothing changes for the links you already have. To follow a web link there, use the reading view, as before.
- **Why now.** The new app AMS Seedboard writes a line, "Open the board in Seedboard", into every note it makes from a board. With this build that line opens the board with one tap (iPhone, iPad) or a ⌘-click (Mac) while the note is open for writing. Before, you had to switch to the reading view first.
- **Never opened from a note.** An address that points at a file on the device does not open, and pictures are not links: they open as pictures, as before. A link to PARAGON itself is not treated as a link to another app, so a tap on it still places the cursor.

**Unchanged.** Everything else of build 338. The reading view, the `[[links]]` to other notes and the pictures in the text work as before.

**Seen / not seen.**
- **Seen:** the rule is checked by a data test (see Tests).
- **Not seen:** a real iPhone or iPad. The tap on the iPhone and iPad, and the ⌘-click and the hand on the Mac, have not yet been tried on real devices.

**Tests.** One new data test for the rule (`MarkdownLinksTests`): which links count, which addresses never open, and which link a tap or click falls on.

## Build 338 · 17 November 2026

**While you pick, the explanation waits behind its info mark.** One change, and it is only about how much text you see when you start picking.

**Changed.**
- **The explanation under "Add an action for today" (the main change).** It is the two lines on Today after you press **Start**: "Press Pick on what matters today. Each pick becomes a block in today's plan; a task with no time asks how long first." (22 words; 20 with task times off). Before (build 337): they were shown by themselves the first 3 times you started picking on a device, and only from the 4th time were they folded behind the small info mark. Now: they are behind the small info mark from the very first time. The list of tasks starts about 2 lines of text higher on the iPhone. A press on the mark shows the lines, another press folds them. The words themselves are unchanged.
- **An honest note.** On a device where you have already started picking (or opened the old Start the day page) more than 3 times, the lines were already folded, so you will see no difference there. The change shows on a newly set-up device, or on one where picking was used fewer than 4 times.
- **Close the day** is unchanged: its explanation is still shown by itself the first 3 times, then behind its info mark.

**Tests.** One new data test for the rule: while picking the explanation is never shown by itself, and in Close the day it is shown by itself the first 3 times. The Review-done test on the Mac (the end of the Weekly review) was the one test that GitHub's Mac could not get through. Since build 337 I looked at it by hand on the Mac: the screen is steady and the button records the review, so the fault is in what GitHub's Mac reports about that one button. Before: the test waited for the list to stop moving and then pressed. Now: it makes one direct press at the place where the button is read right after the End key; where that Mac still cannot say where the button is, the test is skipped there, with the reason written in it. On the iPhone and the iPad it runs as before.

**Unchanged.** Everything else of build 337.

**Seen / not seen.**
- **Seen:** the folded explanation while picking on the iPhone simulator, by day.
- **Not seen:** night, the iPad, the Mac, real devices.

## Build 337 · 17 November 2026

**The final stretch: a tidier picking row, Escape on the Mac, and the guide put right.** Small things, and mostly how picking looks and reads.

**Changed.**
- **The picking row (the main change).** Before (builds 335 and 336): while you picked on Today, a task with no time showed a dashed **How long?** button at the right of its row, although **Pick** on such a task already asks "How long?" first. With **Pick**, the circle, the title and the dashed button, a title such as "Water the plants" wrapped to 2 lines on the iPhone and a long one to 3, also in the Mac's 300-point column. Now: while you pick, a task with no time shows nothing at the right. **Pick** asks "How long?" and then picks it, as before. One row keeps the button: a task you typed into the field is picked at once, with no time, and the foot counts it as 1 hour. That row still shows the dashed **How long?**, so you can give it a time there. A task that has a time keeps its time pill. **Plan the day** is unchanged: the dashed **How long?** stays there. On the Mac the small **Focus on this** button that appears under the pointer is not drawn on picking rows either.
- **The explanation under the field while picking.** Before: four to five sentences, 55 words with task times on and 46 with them off, shown by itself the first 3 times, about half an iPhone screen. Now, with task times on: "Press Pick on what matters today. Each pick becomes a block in today's plan; a task with no time asks how long first." (22 words). With task times off: "Press Pick on the two or three that matter most today. Each pick becomes a one-hour block in today's plan." (20 words). It is still shown by itself the first 3 times, then behind the small info mark.
- **Escape leaves picking on the Mac.** Before: Escape left picking only when something in Today held the keyboard, after a click into the list or the field; otherwise nothing happened. Now: Escape presses **Done** on the dark strip wherever the keyboard is in the main window. Nothing is planned, and the picks are kept for the day, as before.
- **Speed, nothing to see.** Before: every re-read of the notes, after each save and in the look for changes from other devices every 10 seconds, also read every template in full three times, the snippets, the saved-but-unused tags and every Work note. Now: those are read again only when one of their files has another date or size, or a file came or went. With 124 notes you will not feel a difference; it matters as the notes grow.

**Fixed.** The guide (How it works) said some things that were not true. Now:
- The Weekly review's green capsule is named by its words, **Nothing needs attention**.
- The round + on the iPhone is described as what it does: it opens **New**, already set to **Inbox**.
- The picking paragraph no longer speaks of a dashed **How long?** button.
- A stray empty bullet in section 7 and extra blank lines in section 4 are gone.
- In Words, the entries "How long?" and "Task time" follow the change.

**Tests.** The One thing test and the start-screen test now also run on the Mac on GitHub. The Review-done test on the Mac presses only once the list has stopped moving; it was the one red Mac test of build 336, and the app itself was fine. The useless "can a click reach it" probe is gone. New rules: one for the time pill, and 2 for the re-reading of the notes. The Mac proof is GitHub's run after this build, not yet seen.

**Unchanged.** Everything else of build 336.

**Seen / not seen.**
- **Seen:** the picking row on the iPhone simulator, by day: the short explanation, a row with only **Pick**, the circle and the title, and a typed-in task picked with its **How long?**.
- **Not seen:** night, the iPad, real devices.
- **Not proven:** **Escape** leaving picking on the Mac, with a real key press.

## Build 336 · 17 November 2026

**The plan button is narrower on the Mac.** One change, and it is only how it looks. It is the bar at the foot of Today while you pick, the one that appears once a task is picked.

**Changed.**
- **The foot on the Mac and the iPad (the main change).** Before (build 335): the foot ran the whole width of Today. With no note open beside it, Today fills the window, so on a large Mac window the orange button **Plan 1 action** was about 1,060 points wide, and the times on the right of the lines "Picked", "Free until 16:00" and "It fits before 16:00." sat far away from their words. Now: on the Mac and the iPad the foot is at most 420 points wide and sits at the left. The button, **Plan 1 action** or **Plan 2 actions**, is at most 420 points wide, and the times are close to their words.
- **With a note open beside Today (Mac and iPad).** Nothing changes. Today is then a column of about 300 points, and the foot is as wide as the column, as before.
- **On the iPhone.** Nothing changes. The button stays as wide as the screen.

**Found by looking.** I looked at build 335 on a Mac test copy on 17 November. Picking was walked through there from **Start** to **Plan 2 actions** and **Done**, and it worked. The wide button was the one thing that looked wrong.

**Tests.** No new rule, because this is only a width. Two Mac screen tests were repaired: the one for **Review done**, and the one for giving a task a time while picking. These are test changes only, nothing in the app changed for them. Their proof on GitHub's Mac is still open.

**Unchanged.** Everything else of build 335.

**Not seen, not tried.**
- **Not seen:** the iPad, and night on the Mac.
- **Not proven:** **Escape** leaving picking on the Mac. A key cannot be sent to a window that is in the background, so this is still untried.

## Build 335 · 17 November 2026

**Start turns Today into picking.** One change, and it is a big one: the second page, **Start the day**, is gone. Press **Start** on Today's band and Today's own list becomes the picking list. You pick right there, press one button at the foot, and the picks go into today's plan. This is your pick 3 from the picture of 17 November.

**Changed.**
- **Start no longer opens a page (the main change).** Before (up to build 334): **Start** on Today's band opened a second page, **Start the day**, with **Cancel** and **Done** (or **Plan 2 actions**) in its top bar. It listed the same tasks Today already shows, once more, each with a **Pick** button. Now: nothing opens. Today stays where it is and turns into the picking list. Press **Start** again and it turns back. The **Start** button on the band is drawn filled while you pick.
  - **A dark strip** appears right under the band. On the left it says **Picking for today**, on the right it has **Done**.
  - **A card, "This morning".** Before: the top of the old page showed what you wrote last evening, the week's goal and the day's events. Now: at the top of the list a card with two lines, "Last evening:" and the line you wrote in **Close the day**, and "This week:" and the week's goal. Each line is there only when it has something to say. With neither, there is no card. While last evening's note or the week's note is still coming from iCloud, the card says so. The week's goal line that Today shows under the band is not drawn a second time while you pick.
  - **Add an action for today.** Before: the field was on the old page. Now: it is under the card, with its **+**. It works as before: the line goes to the Inbox, dated today, shows under **Due today** and is already picked. On the Mac the cursor starts in this field.
  - **The explanation.** The short paragraph under the field is unchanged: shown by itself the first 3 times, after that behind the small info mark.
  - **Pick on every task.** Before: the old page had its own copy of the list. Now: every task row on Today has **Pick** in front of it (**Picked** once chosen), in Today's own sections and order: **From today's note**, **Next actions**, **Overdue**, **Due today**, **Important, no date**. A task already in today's plan shows **In plan 09:30** (its time) instead of **Pick**. On the iPhone **Pick** is the large button in front of the tick circle (as chosen in build 240). On the Mac and the iPad, where Today is a narrow column, it is the small **Pick** capsule in front.
  - **Marked first last evening.** Tasks you marked **First** in **Close the day** come first, in their own section **Marked first last evening** at the top. They are not drawn a second time further down.
  - **New: more tasks can be picked.** Before: the old page could not pick tasks under **From today's note** and **Important, no date**, because it did not list them. Now: they have **Pick** too.
  - **How long?** Unchanged: a task with no time asks "How long?" when you pick it, only when **Use task times** is on in Settings. While you pick, task rows show the dashed **How long?** button.
  - **The foot.** Before: the plan button sat in the old page's top bar, and with nothing picked it said **Done**. Now: as soon as one task is picked, a bar appears at the foot of Today with one full-colour button, **Plan 1 action** or **Plan 2 actions**. Above it, with **Use task times** on, the lines "Picked", "Free until 16:00" and "It fits before 16:00." (same rules as before). With nothing picked there is no button at the foot; **Done** on the strip is the way out.
  - **What a pick does is unchanged.** A block as long as the task's own time, or one hour when it has none, in the free time left today. A task with a time of day goes in at that time if it is free. The same messages as before, for example "Added 2 actions to today's plan."
- **How picking ends.** Before: **Cancel** or **Done** on the old page. Now, four ways: **Done** on the strip (nothing is planned, the picks are dropped); the plan button (every pick goes into today's plan, then picking ends); pressing **Start** on the band again; **Escape** on the Mac. Picking also ends by itself when the day changes. Your picks are kept while you look at another section or open a note and come back.
- **Today's calendar.** Before: the old page had its own folding box, "Today's calendar events". Now: that box is gone. Today's own **Calendar** section is simply still there.
- **Everything that opened Start the day now opens Today in picking.** Before: the Siri and Shortcuts action **Start the Day**, and a press on the morning reminder, opened the old page. Now: both open Today with picking switched on.
- **The round + button steps aside (iPhone).** Before: it stayed at the bottom right. Now: while you pick, it is hidden, because the foot belongs to the plan button and the field **Add an action for today** takes new lines. It is back as soon as picking ends.
- **Dragging the list down puts the keyboard away (iPhone)** while you pick, as on the old page.
- **Swipes are off while you pick.** Before: a swipe on a task row gave **Done** and **Tomorrow**. Now: not while picking, so a swipe cannot tick a task by mistake. The tick circle and the row's menu work as always.

**Removed.**
- **The page Start the day,** with **Cancel** in its top bar.
- **The three small counts** at the top of that page ("N overdue", "N due today", "N picked"). The section headings and the plan button carry those numbers now.

**Unchanged.**
- **Today when you are not picking** looks exactly as in build 334. Nothing on it moved.
- **Close the day** is still its own page.

**Not seen, not tried.**
- **Seen:** the picking list on the iPhone simulator by day (strip, card, field, Pick and Picked, the foot with its button).
- **Not seen:** the Mac and the iPad (the narrow Today column with the small Pick), and night.
- **Not tried on a real device:** the whole picking list on a real iPhone, a real iPad and a real Mac.
- **Not tried:** Siri's **Start the Day** and the morning reminder opening Today in picking on a real phone.

Tested:
- New rule tests: `TodayPickingTests` (4).
- Screen tests: the tests of Start the day now follow the picking list, and one new screen test was added.
- A Mac screen test for step 9 of the Weekly review was repaired (a test change only, nothing in the app).

## Build 334 · 17 November 2026

**A deleted task's reminder goes within seconds.** Five changes. The main one: when you delete a task, PARAGON now starts a quiet sync by itself, so the reminder in Apple Reminders goes within seconds. The other three: a clearer Pause button on the focus bar, a clearer name in the list of devices, and a hint while the notes are sent to iCloud. New on **One thing**: your own reason from the aspiration, as one quiet line under the task.

**Changed.**
- **A deleted task's reminder.** Before (builds 332 and 333): when you deleted a task on this device, its reminder in Apple Reminders stayed until the next timed sync or until you pressed **Sync now**. Now: PARAGON starts one quiet sync by itself shortly after the delete.
  - **After 12 seconds** when you delete with a button, a menu or a swipe. The **Undo** offer lasts about 8 seconds. It is over by then, so **Undo** never finds the reminder already gone.
  - **After 60 seconds** when a task line is taken out by typing in a note. That may be a line you cut to paste into another note. Pasted within the minute, it keeps its reminder and nothing is deleted.
  - **Several deletes in a row make one sync**, counted from the last delete. A delete by button never cuts short the minute of a typed line.
  - **Quiet.** No message at the foot of the window. If a sync is already running, the quiet one runs once right after it.
  - **Not started** when the timed sync is switched off (set to never), or when PARAGON may not use Reminders.
  - **Undo** brings the task back and its reminder is left alone. **Undo** also takes the task off the list of tasks removed here.
- **Your reason on One thing (new).** Before: the reason you wrote on an aspiration (**Reason…**) showed only on the aspiration's own page. Now: when the task on **One thing** leads to an aspiration with a reason, that reason stands as one quiet line under the task: in the aspiration's gold, in italics, at most 2 lines. PARAGON goes from the task's note (a project or an area) to the goal it serves, on to that goal's own goal, and so on up to the aspiration. With no aspiration above the task, or no reason written, there is no line and no gap. This is your pick 5 of the picture of 17 November. Today and the other daily screens are unchanged.
- **Pause button on the focus bar.** Before: on the bar that shows a running focus timer, the **Pause** / **Go on** button was a pale grey circle (28 points, 18 % see-through). Now: full plan orange (the mark on it is white by day and dark at night), like on the Lock Screen. **Stop** stays the quiet one. The size is the same, 28 points.
- **Devices list** (Settings, Safety, notes folder devices). Before: a device that had synced but had not yet opened a new enough PARAGON was called "Another device". Now: "A device with an older PARAGON". The second line is unchanged.
- **Copying to PARAGON's own folder.** Before: while the step "Sending to iCloud" was at work, the page gave no hint, so a long wait looked like a hang. Now: the page adds the line "This can take some minutes on a slow connection."

**Not seen, not tried.**
- **Not tried on two real devices:** the quiet sync after a delete.
- **Limit:** a line cut and pasted into another note more than a minute later gets a new reminder.
- **Seen by me:** the focus bar's orange button on the iPhone simulator by day, running and paused; the reason line on **One thing** on the iPhone simulator by day.
- **Not seen:** both at night (the simulator stayed in its day look), on the iPad, on the Mac and on a real phone; the new device name and the hint on the copy page (words only).

Tested:
- New rule tests: `QuietSyncAfterRemovalTests` (1) and `OneThingWhyTests` (2).
- Screen tests run again on the iPhone simulator: the focus timer, and One thing.

## Build 333 · 17 November 2026

**On the Mac, the Weekly review's headings no longer lie over each other, and Review done has room under it.** A small build. It changes only the Mac's Weekly review. The iPhone and the iPad are unchanged.

**Changed.**
- **Headings (Mac only).** Before: in the Weekly review on the Mac, the heading of the part you were in stayed stuck at the top of the list while you scrolled, and the next heading slid under it. For a moment one heading lay over the top half of the next, for example "2. Reschedule or drop overdue tasks" over "3. Thin out the loose tasks". With the review folded, as it starts, every heading is followed by another one, so you saw it at almost every scroll. Now: the headings scroll with the list like every other row. None sticks to the top, none lies over another.
  - **The price.** Inside a long open step, the step's heading no longer stays in view while you scroll through its rows.
  - **iPhone and iPad:** unchanged. Their headings never stuck.
- **Room under Review done (Mac only).** Before: scrolled to its end, the button **Review done** sat 16 points above the window's lower edge. Now: there are 42 points of room under it, so it ends 56 points above the edge. iPhone and iPad unchanged.
- **Tests (not visible in the app).** The Mac screen tests on GitHub were red in one test per run for three runs. Each time a press in the last rows of the Weekly review failed (**Review done** twice, the goal box of step 9 once). The test helper that scrolls a button into reach no longer turns round when the list is at its end, because that scrolled the last rows out of the list. The **Review done** test presses the sturdy way. A failing Mac test now leaves a picture of the screen on GitHub (artifact `screen-test-pictures-mac`).

**Not seen, not tried.**
- **Not known when this was written:** whether GitHub's Mac test run is green with this build.
- **Seen by me:** by hand in the Mac test copy (window 900 x 450, by day): I scrolled the folded review from top to end in steps. No heading stuck and none lay over another. **Review done** was 56 points above the edge.
- **Not seen:** an open long step on the Mac, and night.
- **Not tried:** a real mouse click on **Review done** (it was pressed the way assistive software presses).
- No new screen test guards the headings; the Mac screen tests run only on GitHub.

Tested:
- No new rule, so no new rule test. The Mac screen tests were repaired as described above.
- Rule tests in all: 1,145 (unchanged).

## Build 332 · 17 November 2026

**A search field in File it, a calm page with one task, and a deleted task loses its reminder at the next sync.** This build has three parts. Part 1: a task you delete here loses its reminder at the next sync, not 2 minutes later. Part 2: **File it** has a **Search…** row. Part 3: a new page, **One thing**, shows only the one next task.

**Changed.**
- **Search in File it (part 2).** Before: **File it** on the iPhone (and **Move to** on a line's menu, held on the iPhone and the iPad, right-clicked on the Mac) was a menu: **Suggested** (up to 2), **Recent** (up to 3), then **All projects and areas**. With many places that is a long scroll, and a menu cannot hold a field to type in. Now: the menu is as it was, with one new row on top, **Search…**. It is there when you have more than 6 places, the same limit from which the groups show. With 6 places or fewer the menu is as before, with no **Search…**.
  - **The page.** **Search…** opens a small page, **File it**. It shows the words of the line in one small grey line, a search field with the cursor in it at once, and under it the same three groups, **Suggested**, **Recent** and **All projects and areas**, cut down as you type.
  - **The rule.** Every word you type must be somewhere in the place's name. Capitals and accents do not count: "norrkop" finds "Norrköping". Places where a word of the name begins with the first word you typed come first. Example: with "ferry" typed, "Ferry to Gotland" comes before "Plan the ferry trip".
  - **Filing.** A tap on a row files the line and closes the page. **Return** files it to the first row shown. **Cancel** (Escape on the Mac) closes the page and files nothing.
  - **No match.** The page says "No project or area with these words."
- **One thing (part 3).** Before: every screen was a list, and nothing showed only the one next task. Today's purple band had 3 small buttons: **Note**, **Start** and **Close**. Now: the band has a fourth small button, **One** (a ring with the figure 1), to the left of the three. The three keep their places. It opens the page **One thing**. You asked for a page of its own and for nothing on the start screen, so there is nothing there.
  - **The page.** The heading **One thing**, then one task in large type. Under it one small line says why it is the one and which note it is in, for example "Overdue since Friday · Car". Then three buttons: **Done** (full colour; it ticks the task and the next one comes), **Not now** (sets it aside for today and the next one comes) and **Start focus** (starts the focus timer on it and closes the page; it is not shown where a task cannot be focused on). At the foot is a tiny line: "3 more after this", "1 more after this" or "The last one for now". **Close** is top left (Escape on the Mac).
  - **The small line.** "Overdue since yesterday"; "Overdue since Friday" for 2 to 6 days; "Overdue since 2026-11-03" from 7 days on; "Due today at 14:00"; "Due today"; "Next action".
  - **Which task, in this order.** 1. Overdue: the one overdue longest first; on the same day a task with a time comes before one without, and the earlier time first. 2. Due today: tasks with a time first, by time, then those without. 3. The next actions, exactly as **Today** lists them (one per project). Never offered: done or cancelled tasks, tasks you made wait for someone, someday tasks, and anything dated in the future. "Overdue" and "due" go by the same day **Today** uses: the earlier of the do-day and the deadline.
  - **Not now.** It sets the task aside for today, on this device only. Nothing is written into the note. The next day it is forgotten and the task is offered again.
  - **Nothing left.** The page says "Nothing for now." Under it, either "Nothing is overdue, nothing is due today, and no project has a next action waiting." or, when you set tasks aside, "You set 2 tasks aside for today." with a button **Show them again** that brings them back. The main button is **Close**.
- **A task deleted on this device (part 1).** Before (build 331): a reminder whose task line was gone waited about 2 minutes (120 seconds). The first sync only wrote the time down, a later sync at least 2 minutes on deleted the reminder, and the app planned one quiet extra sync 125 seconds later. That wait was there so that a task moved between two notes on another device keeps its reminder when iCloud brings the note it left before the note it went to. Now: the app writes down which tasks you removed on this device. The next sync deletes their reminders in that same sync. That is 0 minutes of waiting instead of about 2.
  - **What counts as removed here:** **Delete** in the Inbox (hold the line, or right-click it, then **Delete**), **Turn into a note**, and a task line you take out by typing in a note's editor.
  - **How the app tells a delete from a move.** After each save made on this device, the app compares the note's tasks before and after. A task that is afterwards in no note at all was removed here. A task moved to another note is still in a note, so it is not a delete and keeps its reminder.
  - **If it comes back** (**Undo** after **Delete**, or a line pasted back), the app forgets it was removed, and the reminder stays.
  - **If you close the app before the sync,** nothing is lost. The list is kept on the device, up to 500 tasks.
  - **Everything else is as in build 331.** A task that disappears any other way, for example through a change that came from another device or from iCloud, still waits the 2 minutes.
  - **Unchanged:** the brake that asks before a sync deletes more than 5 reminders. **Undo** right after **Delete** still puts back the task and its mark.

**Not seen, not tried.**
- A delete does not start a sync by itself. The reminder goes at the next sync: the timed one, **Sync now**, or when you come back to the app. That is as before build 331.
- A line you cut from one note and paste into another counts as removed if a sync runs between the cut and the paste. Then the reminder is made new, and anything you set only in Reminders is lost. **Move to** does not have this.
- Not tried on two real devices.
- **Seen by me:** on the iPhone simulator by day: Today's band with its four buttons, the **File it** menu with **Search…** on top, the search page empty and with letters typed, and **One thing** with a task, after **Not now**, and with nothing left. On the Mac's test copy at night: the band with four buttons, and **One thing** with a task, after **Not now**, **Show it again** and **Close**.
- **Not seen:** the **Search…** row in the Mac's right-click menu and on the iPad, and the search page on the Mac and the iPad.
- **Not seen:** **One thing** on the iPad, the iPhone at night, and any real device.
- **Not tried:** Escape on the Mac's two new pages (the **Close** button was pressed instead), VoiceOver, and the band's four buttons with the largest text size.

Tested:
- Part 1: 4 new rule tests (a task deleted here loses its reminder in the first sync; a task gone by another device's change still waits; a task moved here is never taken for a delete; what was removed here is forgotten when it comes back). The 2 tests of build 331 for moved tasks stay green: 6 in that group.
- Part 2: 5 new rule tests (an empty search keeps everything in order; every word must match; capitals and accents are ignored; a name where a word begins with what you typed comes first; both groups are filtered) and 1 new screen test (the search page files the line).
- Part 3: 8 new rule tests (the longest overdue beats due today; due today goes by time, timed before untimed; a next action comes only after everything due; done, someday, waiting-for and future tasks are never picked; a task set aside is skipped and the next comes; nothing left gives nothing; Today's next actions are the third group; what was set aside counts for one day) and 1 new screen test (One thing shows one task and Not now brings the next).

Rule tests in all: 1,145 (17 more than build 331).

## Build 331 · 16 November 2026

**Filing is quicker, the loose tasks come earlier, a moved task keeps its reminder.** This build has three things from the advisors' round, and one fault that a new test found.

**New.**
- **Quicker filing from the Inbox.** Before: on the iPhone, **File it** opened one flat list of every project and every area, so with 50 places you scrolled to find the one you wanted. Now: two short groups come first, and the whole list follows.
  - **Suggested** has up to 2 places whose name shares a telling word with the line. Little words such as "the", "for" and "and" do not count, and a plural counts as its word ("trips" and "trip" are the same). The place with the most shared words comes first. Example: the line "Book the ferry for the Kungsleden trip" suggests the project "Plan the Kungsleden trip".
  - **Recent** has up to 3 places a task was last moved to on this device, newest first. A place that is already under **Suggested** is not shown again here. The device remembers the last 8 places, so the group stays full when one of them is archived.
  - **All projects and areas** is the whole list in its usual order. Nothing is hidden.
  - With 6 places or fewer there are no groups. A list that short is its own shortcut.
  - The same groups are in **Move to** on a line's menu: hold the line on the iPhone and the iPad, right-click it on the Mac.
  - **Recent** is kept on each device on its own. It is not synced.

**Changed.**
- **Weekly review: "Thin out the loose tasks" is now step 3.** Before, it was step 9, after everything else, and it was easy to reach the end of the review without it. Now it comes right after "2. Reschedule or drop overdue tasks". The old steps 3 to 8 are now steps 4 to 9. A part you had left open stays open: the app carries your remembered step numbers over once. Loose tasks still never count as something left to do.
- **A task's reminder after you delete the task.** Before: when a task's line was gone from your notes, the next sync deleted its reminder at once. Now: the first sync that finds the line gone only writes the time down. The reminder is deleted when a later sync, at least 2 minutes on, still finds the task in no note. What you will see: after you delete a task, its reminder goes after about 2 minutes, not at once. The app plans that one quiet extra sync by itself.
- **The big-change brake counts what would really be deleted.** Before, a reminder whose task line had just gone counted at once. Now only reminders that would really be deleted in that sync count, so a few tasks you moved are not mistaken for a big change.

**Fixed.**
- **A task moved from one note to another could lose its reminder.** Found by a new test. Before: when you moved a task from one note to another on one device (for example filed from the Inbox into a project), another device could get the note the task left from iCloud before the note it went to. A sync in that moment took the task for deleted and deleted its reminder, and made a new one later. Anything you had set only in Reminders, such as its notes or an alert, was lost. Now: the task is not taken for deleted until it has been in no note for at least 2 minutes, and a task that turns up in another note keeps the same reminder.

**Looked at, left as it is, on purpose.**
- **An iCloud copy of a note.** Build 330 listed this as a suspicion: a copy named "Name 2" beside "Name" might double reminders, steal them or delete them. Two new tests show that the guards already in the app hold, so nothing was changed. A note of your own that simply ends in " 2" stays an ordinary note.

**Not seen, not tried.**
- The case with two real devices, and a moved task arriving in the other order, was tested in the sync tests only, not on two devices.
- The new **Suggested** and **Recent** groups were checked by a screen test on the iPhone. They were not looked at on a real iPhone, on the Mac or on the iPad.

Tested: 6 new rule tests (2 for the filing order, 2 for a task moved between notes, 2 for the iCloud copy) and 1 new screen test for the filing groups on the iPhone. Rule tests in all: 1,128.

## Build 330 · 16 November 2026

**Safer, calmer, plainer — what the five advisors found.** On 16 November five advisors read the whole app: one for data safety, one for speed, one for daily use, one for words, one for mindfulness and clarity. This build is what came of it.

**New.**
- **Someday, for one task.** On the task menu (right-click on the Mac, hold on the iPhone and the iPad) there is now **Someday**. On a task that is already put aside it reads **Not someday any more**. It writes the tag #someday on the task's line, the same way #next marks a next action, so you can also type it by hand. Putting a task aside takes its date and time off, and its next-action mark. A deadline stays. A task put aside is never a project's next action. After you press it the app says: "Put aside for someday. Find it in All actions under Someday."
- **A Someday box in All actions.** In the **Mark** row there is a new box, **Someday**. Until it is ticked, tasks put aside are left out of **All actions**. Tick it to see them. Before, there was no way to put a task aside without giving it a date or letting it sit in the list.
- **Weekly review, new step 9: "9. Thin out the loose tasks".** It comes after step 8 and before **Review done**. Loose tasks are the open tasks that nothing else in the week looks at: no date, no deadline, not a waiting-for line, not put aside for someday, not a subtask, not the next action of their project, not in the Inbox, and not in a note that is archived, ended or on hold. The heading counts all of them. The step shows 10 at a time, from the notes you left alone longest (by the day the note's file was last changed). Under each task are three answers: **Today** (gives it today's date), **Someday** (puts it aside) and **Drop** (crosses it out; the line stays in the note). The tick box works as everywhere. The line under the list says: "Tasks with no date that nothing else looks at, from the notes you left alone longest. 10 of N are shown. A few each week is enough." With 10 or fewer, it ends: "Give each a day, put it aside for someday, or drop it." With none, it says **No loose tasks**. The step never opens by itself and never counts as something still to do. Why: about 360 tasks were open and nothing ever brought the undated ones back.
- **A guide you can read.** **How it works** had grown to 72,525 words. Settings › **How it works** (and Help › How PARAGON Works on the Mac) now opens a new, short guide of about 3,300 words. It follows a normal day, in 13 parts. The long text is kept, with the same content, under the name **Every detail**: Settings › **Every detail**, Help › Every Detail on the Mac, and a fourth page in the Help window.

**Changed.**
- **Rename, Archive and Delete check first.** Before they act, they now ask whether the note's file on disk is newer than the copy the app holds, for example an edit from another device that arrived a moment ago. If it is, nothing is removed. The notes are read again and a message says: "“Title” was changed on another device a moment ago, so it was not archived. The newer version is here now. Look at it, then try again." For Delete it says "not deleted", for Rename "not renamed". Before, Archive and Delete put the older copy away and removed the newer file without a word. Rename did the same, but made a backup first.
- **A note that iCloud is still updating is not archived or deleted.** The message: "“Title” is being updated from iCloud, so it was not archived. Try again in a moment." Before, the older copy could be put away.
- **A note in Deleted with no readable date.** Before, a note in Deleted whose "deleted" date could not be read was cleared out at the very next clear-out. Now it counts from the day its file was last written, so it gets its 30 days too.
- **Search keeps its result.** The result is kept until the words, the notes or the day change. Before, the whole search was worked out again at every redraw of the Search page.
- **The Deleted list is read less often.** It is read from its files only when the folder's names changed. Before, it was read at every re-read of the notes, and 63 places ask for one.
- **The month in Calendar counts in one walk.** All its 35 to 42 days are counted in one pass through the tasks. Before, it was one pass per day, so 35 to 42 passes.
- **Reading words in pictures no longer holds up the screen.** Looking through every note for its pictures now runs in the background. Before, it ran on the main thread, 3 seconds after you stopped typing, after each save.
- **Nothing was slow with your 125 notes.** The four speed changes are for the day you have 5 to 10 times as many.
- **Start the day.** The "N overdue" capsule has no exclamation mark any more and is in the calm evening colour, not orange.
- **Today.** The **Overdue** heading is in the evening colour, not the attention colour. From 10 overdue tasks on, one line stands above them: "It happens. The two buttons beside the heading move them all to today or to tomorrow." The word **Overdue** itself stays everywhere: one name for one thing. "Waiting from before" would have been mixed up with **Waiting for**.
- **Today, late review.** The line now reads "Last weekly review: 9 days ago. Whenever you are ready." Before: "Last weekly review: 9 days ago."
- **Close the day.** When nothing was ticked: "No task was ticked off today. That is a day too."
- **Weekly review.** After **Review done**, the line "Review done today" is followed by "That is enough for this week."
- **The word "vault" is gone from the screens**, about 44 places. The place is "your notes folder"; what is in it is "your notes". Settings › **Vault** is now Settings › **Notes folder**. **Close vault** is **Close notes folder**. **Choose a vault folder…** is **Choose your notes folder…**. **Second copy, outside the vault** is **Second copy, outside your notes folder**.
- **Settings › Reminders sync** no longer talks about a hidden folder and task ids. It now says: "PARAGON remembers on each device what it has synced, and marks each task with a small hidden code so a task and its reminder stay linked."
- **Seven error messages now say what to do.** For example: "The picture could not be saved. Check that your notes folder is reachable and try again." The Map: "The Map could not be saved as a picture. Try again, or choose another place to save it." Reminders: "The reminders could not be changed. Open Settings › Privacy & Security › Reminders and check that PARAGON may use them, then sync again."

**Fixed.**
- Archive and Delete could remove a newer file from another device after putting the older copy away, without a word (see **Changed**). They now stop and say so.
- **A task that had never been synced could not be renamed.** A task gets a small hidden code at its first sync with Reminders. Until then, renaming it, taking its next-action mark off, or (new) putting it aside for someday did nothing and said nothing. All three work now. The new screen test found it.
- A note in Deleted with an unreadable date could be cleared out at once, with none of its 30 days (see **Changed**).

**Looked at, left as it is, on purpose.**
- **Restore puts back the sync memory.** A restore also puts back the Reminders sync memory from the day of the copy. An advisor asked whether that could do harm. Followed through in the code, it looks like the safer way: your notes and their memory go back together, so what was changed in Reminders since then comes in again at the next sync. It was not tried with real Reminders, so nothing was changed here.

**Looked at, not changed. Still open.**
- Two advisor points are suspicions that need more looking before anything is changed: a task moved between two notes while iCloud delivers the notes in the other order; and an iCloud copy named "Name 2" being synced as a note of its own.
- The first read of all notes at the start is still on the main thread.
- Folding **Start the day** into **Today**, and a quicker way to file from the iPhone Inbox, are ideas. They are not built.

Tested: 8 new rule tests and 1 new screen test.

## Build 329 · 16 November 2026

**A start screen that waits for you.** At every fresh start, on the iPhone, the iPad and the Mac, PARAGON now shows a calm start screen first, and it stays until you tap it.

**New.**
- **The start screen.** It has the dark slate ground of the app icon (the same by day and by night) and the icon's white hand-drawn drawing, a tick and three squares. Under it: the name **PARAGON**, the day ("Monday 2026-11-16"), one line of what is waiting ("3 due today · 1 in the Inbox"), the words **Tap to start** (on the Mac: **Click or press a key to start**) and the version ("1.0 (329)").
- **It waits for you.** It does not go away by itself. Tap it (on the Mac: click it or press any key) and you are in. This was your own choice on 16 November: "Only when I tap".
- **What the line counts.** **Due today** counts open tasks due today or earlier, deadlines included, the archive left out. It is the same number the **Today** row uses for what is due. The Inbox number is the open tasks in the Inbox note. A zero is said in words: "Nothing due today", "Inbox empty". Both numbers appear as soon as your notes have opened; until then only the day shows.
- **It never stands in the way of a place you asked for by name.** It is not shown, or leaves at once, when PARAGON is opened by a line or number on a widget, a note link, a Siri or Shortcuts action that opens the app (**Open Today**, **Start the day**, **Close the day**), a press on one of PARAGON's reminders (evening, morning, weekly review), or a note pressed in the iPhone's own search. Coming back to PARAGON from another app does not show it again; only a fresh start does.

**Fixed.**
- Since your notes live in PARAGON's own iCloud folder (the copy of 16 November), the old welcome page flashed past for a moment at every start: four coloured squares, "PARAGON" and the text about choosing a folder. The folder takes a moment to open. Now only one quiet line shows while the notes open ("Opening your notes…"), and the welcome page shows only when there really is no notes folder. That page now carries the app icon too: the four squares were the old logo from before the app icon changed in build 311, and they are gone.

**Under the bonnet: the automatic tests.**
- The rule has its own tests. The screen tests start without the start screen; one new screen test asks for it and taps it away.
- The iPad walk-through on its side now presses a sidebar row up to three times when a press changed nothing (a GitHub run on 16 November failed at "landscape 07 All actions").

**Not changed, on purpose.**
- Every note, copy and sync rule.
- Where widgets, Siri actions, reminders and links take you.

## Build 328 · 16 November 2026

**The Map no longer freezes on the iPhone.** On the iPhone and the iPad, opening the Map (**Browse › Map**) could freeze PARAGON. Now it opens at once and shows the whole map. Your notes are not touched.

**Before (builds 316 to 327).**
- Opening the Map on the iPhone or iPad could freeze PARAGON: the screen stopped answering and the app worked at full power in the background.
- It was found on 16 November by the automatic screen tests, the first time they could run again since build 300. The Map test took 5 and a half minutes and then failed.
- The fault came in with the Map changes of builds 316 and 324 ("the Map opens whole").
- An honest note: I saw it on the iPhone simulator with the small set of test notes. Whether it also froze with your own notes on your own iPhone, I do not know.

**Now (build 328).**
- The Map opens at once and shows the whole map. The same test now takes 19 seconds instead of 5 and a half minutes.
- On the iPhone the map sits in the middle of the page, not at the top.

**Under the bonnet: the automatic tests (continuing build 326).**
- GitHub's tests run on the newer test Mac since build 326. On 16 November the rule tests and the app build passed there for the first time since build 281.
- iPhone screen tests: they ran to the end for the first time since build 300. Three failed, and all three are repaired in this build: the Map freeze above (a real fault); the Done page's squares could not be found by the tests, because a label meant for the search field of a Browse list was handed to everything inside the list (nothing a person sees; removed); and the "give a task a time" test pressed a button hidden behind the keyboard (the test now puts the keyboard away first).
- iPad screen tests: both walk-throughs are repaired. They pressed rows hidden under the sync line at the foot of the sidebar, and in landscape the sidebar covered the list after the Map. They passed twice in a row on the simulator.
- Mac screen tests: 43 of 65 pass (this morning 15 of 65). 22 still fail on GitHub, most because the app is not the front window when the test clicks. Being worked on, not finished in this build.
- The time limits of the test jobs were raised (iPhone 45 to 90 minutes, Mac 30 to 75), because the tests now run to the end instead of failing at once.

**Not changed, on purpose.**
- The Map on the Mac looks and works as before.
- Every note, copy and sync rule.

## Build 327 · 16 November 2026

**The card stays whole when you tick a task.** On the iPhone, a coloured card no longer shows a pale band for a moment when you tick a task. iPad and Mac are unchanged, and your notes are not touched.

**Before (builds 318 to 326).**
- When you ticked a task in a list on the iPhone, most visibly on Today, the row faded away together with its part of the coloured card. For about a quarter of a second (0.25) the page behind showed through as a pale band across the card, until the rows below had closed up.

**Now (build 327).**
- Only the words of the row fade. The card keeps its colour the whole time and the rows below close up over it. The same holds when a row leaves by a swipe: **Done** from the left, **Tomorrow** from the right.
- It works in every iPhone list that shows tasks on cards: **Today**, **Actions**, the **Inbox** and the lists you open from **Browse**.
- This was point 9 on the designer's list of build 318. Build 325 did the first half (the circle shows filled for a tenth of a second before the row leaves); this build does the second half.

**Not changed, on purpose.**
- When the last row of a card is ticked, the card really gets shorter, so that row fades away as before.
- With **Reduce Motion** switched on in the iPhone's settings nothing moves, as before.
- The iPad and the Mac look and behave as in build 326.

**How it was checked.** I filmed the iPhone simulator and looked at the film picture by picture (60 pictures a second), before and after, for a row in the middle of a card and for the first row of a card (its rounded top corners stay round). Not filmed: the last row, night mode, a swipe, and a real iPhone.

## Build 326 · 16 November 2026

**Safety at a glance, a wide Today widget, tests that guard again.** One new place that tells you whether your notes are safe, a big Today widget for the iPad, and a repair of the automatic tests. Nothing you set changes, and your notes are not touched.

**Before (build 325).**
- To know whether your notes were safe you had to look in several places: the copies, the second copy, the conflict copies, the Reminders sync and the list of devices.
- An older PARAGON on one device could go unnoticed. A device on an older build can rewrite a task line and drop things only the newer build knows (this happened with the new repeat rules in build 316).
- The widgets came in the small, medium and large sizes. The iPad had no widget that shows tasks and plan side by side.
- The automatic tests that run on GitHub after every change had been failing on every build since build 282 (2026-11-09), and nobody saw it.

**Now (build 326).**
- 1. **Safety, at the top of Settings (iPhone, iPad and Mac).** One line says **Everything is safe** with a green tick, or **N things to look at** in amber, for example "1 thing to look at". What needs a look is shown straight away, in amber. Press **Details** and you see one line each for:
  - **Devices.** Every device that uses these notes, with its PARAGON build number and the day it was last seen. This device is marked. When all run the same build it says "All 3 devices run PARAGON 326". When one is behind it names it, for example "iPad mini runs PARAGON 325, the newest here is 326. Update iPad mini in TestFlight.", in amber. A device that has not been seen for 60 days is not counted.
  - **Copies inside the notes folder.** When the newest was made. Amber when there is none, or when the newest is older than 2 days.
  - **The second copy outside the notes folder.** When it was last made. Amber when it was never made or is older than 2 days.
  - **Conflict copies.** "No conflict copies", or how many there are and their names. That means notes named like "Meeting (conflict 2026-11-16 0752)" and the doubled files iCloud makes, such as "Inbox 2" when "Inbox" also exists. Amber when there is any.
  - **Reminders sync.** When it last ran. Amber when the last sync reported conflicts.
  - Nothing on this page changes anything. It only looks.
- 2. **A warning when devices run different builds.** A small amber dot sits on the Settings gear (iPhone and iPad) when Safety has something to look at. The Mac has no gear on screen, so there one small amber line, "Safety: 1 thing to look at", shows at the foot of the sidebar; a click opens Settings. The Safety line names the device to update, so you know which one to open in TestFlight.
- 3. **A wide Today widget for the iPad: "Today, wide".** It is the extra-large widget size, and PARAGON also offers it on the Mac where that size exists. On the left are today's actions (what is due today or earlier, then your next actions), each with a circle that ticks it off, as in the other widgets. On the right is today's plan: the time block on now or next, and the next hours with your blocks and calendar events. Tapping a line opens its note, tapping the plan opens Time Blocks, tapping anywhere else opens Today.

**Under the bonnet - tests that guard again.** An honest account of something that was wrong:
- The automatic tests that run on GitHub after every change had been red on every build since build 282 (2026-11-09). It went unnoticed because nobody looked at those runs; the upload only asked the launch check. There were three causes, and all three are fixed:
  - **A look rule.** A label in the goal number curve was drawn at a text size outside the app's one scale of text sizes (since build 318). It now uses the scale's smallest size. On the Mac it looks the same as before.
  - **GitHub's test Mac was too old.** It could not build the iPhone and iPad screen tests (since build 300). It now uses a current one.
  - **The Mac screen tests could not press the sidebar.** One test opens the Map in its own window; the Mac brought that window back at every later start, in front of the main window, and 47 tests failed on it. The tests now start without windows from last time, and two tests were corrected for the Mac window of build 314.
- **The release script is stricter.** Before every upload to TestFlight it now runs the rule tests as well as the launch check, and it refuses to upload when one of them fails. Until now it only ran the launch check.
- **A restore was tried.** On 2026-11-16 the newest copy inside the notes folder (made 10:21) was put into an empty throwaway folder and compared note by note with your live notes: 124 notes, 123 identical, 1 changed since the copy was made (the Inbox), none missing. The second copy outside the notes folder was not tried this time: on the Mac it sits in PARAGON's own private storage, which macOS guards from other programs.
- **Tidied.** Old work copies of the code were removed from the code folder. This has no effect on the app.

**Not changed.** Your notes, the copies, the Reminders sync, **Close the day**, the other widgets and every button's place.

## Build 325 · 16 November 2026

**Deadlines count, and a polish round.** One change in how tasks are counted, and many small fixes to the look. Nothing you set changes.

**Before (build 324).**
- **Overdue**, **Due today**, the widgets, the **Weekly review** and the rest went by the task's date only. A passed deadline made only the red flag on the row.
- An iPhone or iPad showed in the list of devices as "iPhone" or "iPad".
- Opening the page of PARAGON's own iCloud folder could make an empty **PARAGON** folder in iCloud Drive.

**Now (build 325).**
- 1. **Deadlines count (you said yes).** A task is overdue when its date **or** its deadline (@deadline) has passed. A task whose deadline is today shows under **Due today**, even when its date is later or missing. This holds on **Today** (**Overdue** and **Due today**), in the widgets (the numbers and the red rows), in the **Weekly review** step "2. Reschedule or drop overdue tasks", in a project's health, in the shortcut answer **What Is Due Today?**, in the suggestions of **Start Focus** and in the actions in **Plan**. **Close the day** still moves only tasks whose date is today or earlier, because moving a task does not change its deadline.
- 2. **Own names for iPhone and iPad.** The list of devices shows the model name, for example "iPad mini" or "iPhone 17 Pro", not just "iPhone" or "iPad".
- 3. **No empty folder by looking.** PARAGON no longer makes an empty **PARAGON** folder in iCloud Drive just because you look at the page. It is made when you press **Copy my notes**.
- 4. **A deleted note stays deleted.** A note you deleted before the copy no longer comes back when a device that was offline for a long time follows.
- 5. **A calmer look** (points from the designer, builds 317 to 319):
  - **Goals:** the list shows one per cent, the number's, for example "285 km · 65 %". A goal row is as short as a row without a number. The dashed target line shows its value. The button says "Number: 285 of 440 km".
  - **Weekly review:** the rows are tighter. No lone dash stands before a line with a picture or a PDF.
  - **Add bar:** it hides while a number window is open.
  - **Today:** when you tick a task, its circle fills for a moment before the row leaves.
  - **Share sheet:** the words field is one line and grows when you write more.
  - **Widgets and Lock Screen:** the banner of the focus timer says "of 45 min" in a new place. The widget **Today's plan** names even a 30-minute block and starts half an hour before now (before: at the full hour). The small widget has the sun in its heading. The foot line shows only when something is wrong.
  - **Search:** the wording is "Notes in the search".
  - **Copy to your own folder:** when PARAGON says no, it names the folder and has a **Show** button. **Stop** closes the page with "Stopped. Your notes are where they were." The finished page is in parts with headings.
  - **Settings › Vault:** one row. Its main button is full colour.
  - **Mac:** "Set" is now "Save" in the date windows.
  - **Icon picker:** **Cancel** is in the app's colour, not grey.
- 6. **Mac: restore from the iPhone's inside backups.** Before, the backups the iPhone made inside the notes folder stayed "not downloaded" on the Mac, so a restore from them could not start. Now the Mac asks iCloud to fetch them, at most once an hour.
- 7. **A lighter start (the iPad crash).** PARAGON keeps a fault log. One check in it ran on every change on the screen, hundreds of times right after a start, and each time it was slow. Now it runs at most once every 5 seconds. This is the most likely cause of the iPad that closed at every start right after the update to 322. The crash report itself had not reached Apple yet when this was built.

**Not changed.** **Close the day**, the weekly review reminder (Sunday 17:00) and every button's place.

## Build 324 · 16 November 2026

**iPhone: stronger cards, the Map opens whole, and a search field in each list.** Three of your picks from the polish list. All three are iPhone only. The Mac and the iPad are unchanged, and so is the night look.

**Before (build 323).**
- By day a card carried 12 % of its part's colour (7 % before build 316). In **Settings** and **Today** a card was #EDEAF5 on the page #F3F5F8.
- The Map opened at full size (100 %). A box at the right edge was cut off, and you had to zoom out yourself.
- The iPhone had no search inside one list, only **Search** over everything. **Tags** had its own **Find a tag** field.

**Now (build 324).**
- 1. Cards by day are clearly stronger: a card carries 20 % of its part's colour (before 12 %). You chose option 3 of a picture with 12, 16 and 20 %. In **Settings** and **Today** a card is #E1DCEE on the page #F3F5F8 (before #EDEAF5). At night the share is still 13 %.
- 2. The Map opens showing the whole map. It picks the largest zoom step at which everything fits the width, once per visit. There are 3 new smaller steps, 30 %, 40 % and 50 %, besides 60 to 150 %. The zoom buttons work as before.
- 3. A search field inside each list opened from **Browse**. Pull the list down and it says, for example, **Search in Projects**. It is in 12 lists: **Projects**, **Areas**, **Resources**, **Archive**, **Goals**, **Aspirations**, **All actions**, **Done**, **Recent**, **Deleted**, **Tags** and **Work**. It finds by title (in the task lists by the task's words, in **Tags** by the tag's name) and ignores capitals and accents. When nothing fits it says **Nothing found**.
- The **Find a tag** field is gone from **Tags** on the iPhone, so there is one field only.
- No field in **Inbox**, **Today**, **Calendar**, **Review**, **Map**, **Plan**, **Templates** and **Snippets**.

**Not changed.** The weekly review reminder stays on Sunday at 17:00 (you were asked).

## Build 323 · 16 November 2026

**iPad: Settings is easy to find.** Two ways in, always there. The iPhone and the Mac are unchanged.

**Before (build 322).**
- On an iPad held upright (you use an iPad mini) the top bar had no gear at all. The only way into **Settings** was the small sync ring at the foot of the left-hand list. You said: "You cannot hide the app settings behind the sync button."
- On a wide iPad a gear sat at the top right of the page. On the upright iPad mini it was not there.

**Now (build 323).**
- 1 new way: a gear at the top left of the left-hand list, beside the name **PARAGON**. It is there in both positions of the iPad.
- 1 new way: a row named **Settings** at the end of the list, under **Tools** and above the version line. It looks like the other rows and opens the same page.
- The sync ring at the foot of the list still opens Settings at the sync part (**Sync settings…**). Nothing was removed.
- iPhone: **Browse › Settings**, as before. Mac: **PARAGON › Settings…** (⌘,), as before.

## Build 322 · 16 November 2026

**Four fixes: the white screen on iOS 27, the ring round the sheet buttons on the Mac, doubled tasks after you change the notes folder, and two bands on the iPhone.** Nothing new to learn. Every button stays where it was.

**Before (build 321).**
- On a fresh iPhone with iOS 27, PARAGON could stay a white screen at start, for good. It was seen on the iOS 27 simulator in builds 315 to 321.
- On the Mac, the outline round **Cancel**, **Stop**, **Close** and **Not now** (the outline that shows which button the keyboard is on) was wider than the button. On **Stop** in "Copying your notes" the grey button filled about 80 % of the outline, with a white strip at the right. You found this on 14 November.
- After **Choose folder…**, two devices could each write the same new reminder into the Inbox with a different hidden code. iCloud then kept a second file, a conflict copy. You saw it on 16 November with 3 tasks.
- On the iPhone, the coloured band on **Map** and on **Search** said only the date, the same as on **Today**.

**1. iPhone: no more white screen at start on iOS 27.**
- What happened: at start PARAGON asked the notification service of the iPhone to clear and set up the reminders, and waited for the answer. On a fresh iPhone with iOS 27 the answer never came. The window never showed.
- Now: the morning and evening reminders and the notice of the focus timer are set up in the background, in one line, one after the other. The window shows at once. The reminders are set up as before, only a moment later.
- Nothing you set in **Settings** changed. The reminders come at the same times.

**2. Mac: the outline round a sheet button fits the button.**
- What happened: Apple's grey button drew its outline wider than its own grey shape.
- Now: **Cancel**, **Stop**, **Close** and **Not now** on 9 sheets are drawn by PARAGON. The grey fill is soft and covers the whole button. It has the same shape and the same height as the coloured main button beside it, so the outline sits exactly round it.
- The touch shape of the main button now has the same round corners as its fill. Before, the outline round it was 1 point rounder than the colour.
- The iPhone and the iPad are unchanged.

**3. Sync: no doubled tasks after you change the notes folder.**
- What happened: after **Choose folder…**, PARAGON could forget which task and reminder belong together. Two devices then each wrote the same new reminder as a new line.
- Now: before PARAGON writes a reminder as a new line, it looks in that note for a task with the same words (capital letters do not count) that no reminder owns yet. A task that is open, or ticked like the reminder, is linked to the reminder. No second line is written.
- A task that already has its reminder is never taken. Lines with different words are written as before.
- A test checks it: a reminder with the words of a task without a link joins that task and adds no line.

**4. iPhone: the band on Map and on Search says something of its own.**
- **Map**: before, the date. Now, for example "12 projects in 5 areas". With 1 it says "1 project" and "1 area".
- **Search**: before, the date. Now, "Notes, tasks and words".
- **Today** keeps the date.

**Still to do in the trial:** the harder cases, one at a time. Your real notes have not been copied.

## Build 321 · 14 November 2026

**Two faults found in the trial of PARAGON's own folder, on real devices.** You tried the copy with throwaway notes on the Mac and the iPhone. The copy itself went well: every file was the same afterwards, and no reminder was lost or doubled. Two smaller things showed, and both are fixed here.

**Before (build 320).**
- On the Mac, the sync ring could stay yellow with the word "iCloud", and **Sync now** did nothing more. Only closing and opening PARAGON helped.
- On the iPhone, after a sync the two arrows could sit at the side of the sync ring, not in its middle.

**1. Mac and iPhone: a sync that waits for iCloud starts again by itself.**
- What happened: a note had an older copy on the device while iCloud held a newer one. PARAGON waits then, so it never writes over the newer text. That is right. But when the newer copy arrived, PARAGON did not look again, so it waited for good.
- Now: every 10 seconds PARAGON looks at the notes it is waiting for. When they are all here, it reads the notes again and the waiting sync starts by itself.
- This fault was in PARAGON before the own folder came. It shows more easily there.

**2. The arrows stay in the middle of the sync ring.**
- What happened: the turning of the arrows was an animation that repeats for ever. On the iPhone it also took hold of the arrows' place, so they slid sideways and stayed there.
- Now: the turning reaches only the turn, not the place. The arrows turn once a second while a sync runs and stand still in the middle afterwards. With Reduce Motion they do not turn, as before.
- A first try drew the turn from the clock. The check before every upload found that it kept the iPhone busy at start, so it did not go out.

**Still to do in the trial:** the harder cases, one at a time. Your real notes have not been copied.

## Build 320 · 14 November 2026

**Words only: copy, not move.** You looked at **Settings › Vault** and said: "I'm not happy with this text. It implies that something is moved." You are right: PARAGON copies your notes into its own folder, checks every file, and then uses the copy. Your old folder stays as it is. Build 320 says so everywhere you read it: in **Settings › Vault**, on every page about PARAGON's own folder, on the bar, in the messages, and in **How it works**. Only words changed. No rule, no check, no order and no button place changed. No button was moved and no screen was put in another order.

**Before (build 319).**
- The button in **Settings › Vault** was **Move to PARAGON's own folder…**, the page was **Move your notes to PARAGON's own folder**, and the main button was **Move my notes**.
- Your other devices showed **Your notes have moved**.
- The messages said "the move", "moved" and "Nothing was moved".

### Settings › Vault

**1. The button.**
- Before: **Move to PARAGON's own folder…**
- Now: **Copy to PARAGON's own folder…**

**2. The grey line under it.**
- Before: "PARAGON can keep the notes in a folder of its own in iCloud Drive and open it by itself on every device. Nothing happens until you say so."
- Now: "PARAGON can copy the notes into a folder of its own in iCloud Drive and open it by itself on every device. Your old folder stays as it is. Nothing happens until you say so."

**3. The button on a device that has not followed yet.**
- Before: **Your notes have moved…**
- Now: **Your notes are in a new place…**

### The offer page

**4. The title.**
- Before: **Move your notes to PARAGON's own folder**
- Now: **Copy your notes to PARAGON's own folder**

**5. A new first line under What happens.**
- Before: the 4 steps only.
- Now: "PARAGON copies your notes, checks every file, and then uses the copy. Your old folder stays as it is." Then the same 4 steps.

**6. The line about Reminders.**
- Before: "Reminders sync is paused during the move and goes on afterwards."
- Now: "Reminders sync is paused while the notes are copied and goes on afterwards."

**7. The line under Your devices.**
- Before: "Move on one device only. On your other devices PARAGON then shows “Your notes have moved”: press Open… there."
- Now: "Copy on one device only. On your other devices PARAGON then shows “Your notes are in a new place”: press Open… there."

**8. The main button.**
- Before: **Move my notes**
- Now: **Copy my notes**

**9. The warnings on the page.**
- Before: "Another device is moving the notes". Now: "Another device is copying the notes".
- Before: "… So PARAGON does not move the notes yet." Now: "… So PARAGON does not copy the notes yet."
- Before: "… started a move on 2026-11-14 and has not finished it. Finish the move on that device, or try again tomorrow." Now: "… started copying on 2026-11-14 and has not finished it. Finish it on that device, or try again tomorrow."

### While it works, and the end

**10. The page titles.**
- Before: **Moving your notes**. Now: **Copying your notes**.
- Before: **Your notes were not moved**. Now: **Your notes were not copied**.
- Before: **Nothing was moved**. Now: **Nothing was copied**.

**11. After Stop.**
- Before: "The move was stopped. Your notes are where they were."
- Now: "The copy was stopped. Your notes are where they were."

**12. The messages when something stops it.**
- Before: "… so nothing was moved." and "… Nothing was moved." Now: "… so nothing was copied." and "… Nothing was copied." These are 7 messages.
- Before: "The move could not be finished: …" Now: "The copy could not be finished: …"
- Before: "The list of files made at the move is not on this device yet." Now: "The list of files made when the notes were copied is not on this device yet."
- Before: "Your notes are already in that place: … moved them. … PARAGON will soon show “Your notes have moved” on this device." Now: "Your notes are already in that place: … copied them. … PARAGON will soon show “Your notes are in a new place” on this device."
- Before: "… is moving your notes too. Two devices must not move them at the same time, so this move stopped. …" Now: "… is copying your notes too. Two devices must not copy them at the same time, so this copy stopped. …"

**13. The last page.**
- Before: "On your other devices PARAGON shows “Your notes have moved”. Press Open… there when iCloud has brought everything."
- Now: "On your other devices PARAGON shows “Your notes are in a new place”. Press Open… there when iCloud has brought everything."

### On your other devices

**14. The bar at the top of the window.**
- Before: "Your notes have moved to iCloud Drive › PARAGON." Now: "Your notes are in a new place: iCloud Drive › PARAGON."
- Before: "Your notes have moved. Waiting for iCloud: 87 of 125 files." Now: "Your notes are in a new place. Waiting for iCloud: 87 of 125 files."
- Before: "Your notes have moved. PARAGON cannot reach the new place on this iPhone." Now: "Your notes are in a new place. PARAGON cannot reach it on this iPhone."
- Before: "… is moving your notes back into this folder. …" Now: "… is copying your notes back into this folder. …"
- Before: "3 files were changed in the old folder after the move." Now: "3 files were changed in the old folder since the copy." The title of the page behind **Look…** changed in the same way.

**15. The page behind Open… and More….**
- Before: the title **Your notes have moved**, and "They are now in iCloud Drive › PARAGON. The move was made on 2026-11-14, on the device “MacBook Pro”."
- Now: the title **Your notes are in a new place**, and "On 2026-11-14 “MacBook Pro” copied them to iCloud Drive › PARAGON."
- Before: "What you changed on this iPhone since the move comes along." Now: "What you changed on this iPhone since then comes along."
- Before: "2 files from the list made at the move are not there. You have probably deleted or renamed them after the move:" Now: "2 files from the list made when the notes were copied are not there. You have probably deleted or renamed them since then:"
- Before: "Nothing had changed on this iPhone since the move." Now: "Nothing had changed on this iPhone since the copy."

**16. Sync now, while a device has not followed.**
- Before: "Reminders sync is paused: your notes have moved to another folder."
- Now: "Reminders sync is paused: your notes are in another folder now."

### Go back, the welcome screen, and the text file

**17. The page Go back to the old folder.**
- Before: "A file in the old folder that is replaced, or that you have deleted since the move, is set aside there, not deleted." Now: "… since the copy, …"
- Before: "They follow: PARAGON shows “Your notes have moved” there. Press Open… on each." Now: "They follow: PARAGON shows “Your notes are in a new place” there. Press Open… on each."
- **Go back to the old folder…** and **Go back** are as before.

**18. The welcome screen, and opening a folder that is still being filled.**
- Before: "2 files from the list made at the move are not here. …" Now: "2 files from the list made when the notes were copied are not here. …"
- Before: "A move into iCloud Drive › PARAGON was started on 2026-11-14 by Martin's Mac and has not finished. …" Now: "Martin's Mac started copying the notes into iCloud Drive › PARAGON on 2026-11-14 and has not finished. …"
- Before: "A move into this folder was started on 2026-11-14 by Martin's Mac and has not finished. …" Now: "Martin's Mac started copying notes into this folder on 2026-11-14 and has not finished. …"

**19. The words inside the small text file in the old folder.**
- Before: "PARAGON moved these notes to … The move was made on the device …", "This folder is the old copy." and "… where the notes went."
- Now: "PARAGON copied these notes to … The copy was made on the device …", "This folder is the old folder." and "… where the notes are now."

### What still says "move", and why

- **One file name.** The small text file in the old folder is still called **PARAGON has moved these notes.txt**. Devices with build 319 look for exactly this name, so it must stay. The words inside the file now say "copied".
- **One hidden folder name.** After **Go back**, older files are kept in a hidden folder called "Set aside by a move". The page names it as it is.
- **One backup label.** The backup copy that PARAGON makes before it copies your notes is listed with the words "before move". These words are part of the backup folder's name.
- Words about moving a task or a note, such as **Move to Archive** and "Moved to tomorrow.", are about something else and are as before.

### Also in this build

- **How it works** says "copy" in the chapters **PARAGON's own iCloud folder**, **Your vault**, **Reminders sync** and **Backups**, and has a new chapter **Exact details (build 320)** with this list.
- A device with build 319 and a device with build 320 work together. A device is ready for the copy when it has opened build 319 or newer, as before.
- The tests: 1 test reads the new words of the text file. Nothing else changed in the tests.

## Build 319 · 13 November 2026

Build 320 changed the words: where this entry says move, the app now says copy.

**PARAGON can now keep your notes in a folder of its own: iCloud Drive › PARAGON.** This build has 1 new thing. PARAGON gets its own folder in iCloud Drive. A device that uses this folder opens it by itself at every start, so there is no folder to choose and no folder to lose. Your notes get there by a move that you start yourself, 1 time, on 1 device. The move is only offered. No button was moved and no screen was put in another order.

**After the designer's look.** A strict designer walked through every page of the move on a test phone, with an ordinary folder standing in for iCloud, and changed these before the upload:
- The offer page is a full page with headed parts: **Where your notes will be**, **What happens** (steps 1 to 4), **Nothing is deleted** and **Your devices**. Before, it was a half-height page of grey text, and the devices were below the edge.
- When a device is not ready, the reason stands first, in a warning box.
- While the move is at work the page shows five steps: done, at work with its count, or waiting. Before, it was one line on an empty page.
- The bar "Your notes have moved" is quiet and tinted, with a small button. Before, it was orange with a large button.
- Words: "is paused" where it said "rests"; "Please wait. This takes a moment." on the pages that have no **Stop**; after a **Stop**: "The move was stopped. Your notes are where they were."
- Not shown on the test phone, because they pass in an instant without real iCloud: "Sending to iCloud", "Switching" and the page after **Stop**.

**Please read this first.**
- **Nothing moves by itself.** Your notes stay in the folder they are in today. They move only when you press **Move my notes**.
- **In this build, please do NOT move your real notes yet.** First we try the move together, with a small set of notes that may be thrown away. Only when that has worked on your iPhone, iPad and Mac do we move the real notes.
- **Why.** Everything in this build was tried with ordinary folders that stood in for iCloud. The move was never tried with real iCloud on real devices. The part **Not yet tried with real iCloud**, at the end of this entry, lists what only real devices can show.
- **The old folder is always kept.** A move is a copy. PARAGON never deletes the old folder, and never deletes a note in it. You decide later when it can go, and you delete it yourself.

**Before (build 318).**
- Your notes lived in a folder you chose once, for example "PARAGON Vault" in iCloud Drive. Each device remembered that folder by itself.
- When a device lost the folder, PARAGON showed the welcome screen with **Choose a vault folder…**, and you had to find the folder again.
- PARAGON had no folder of its own, and there was no way to move the notes.
- **Settings › Vault** had the folder row, **Choose folder…**, **Show in Finder** (Mac only) and **Close vault**. The iPhone and the iPad had no button that shows the folder.

### What changes even if you never move

**1. Each device writes 1 small file into your notes folder.**
- Before: PARAGON 318 did not write this file.
- Now: the first time build 319 opens your notes on a device, it writes 1 small file: `.ams-para/devices/` and then the device's id, ending in `.json`. It holds the device's name, its kind (iPhone, iPad or Mac), the build number and the date.
- The file is written again only when the build or the name changes, and otherwise 1 time a day at most.
- Why: the page for the move reads these files. So it can tell you which devices have opened build 319.
- The folder `.ams-para` is hidden. You do not see these files in Files or Finder unless you show hidden files.

**2. PARAGON looks for the marks of a move.**
- Before: —
- Now: before every Reminders sync, and every 30 seconds while your notes are open, PARAGON looks for 3 small files in the notes folder. These are the marks a move writes. In a folder that was never moved they are not there, and everything runs as in build 318.
- This look only reads. It writes nothing.

**3. A folder "PARAGON" may appear in iCloud Drive.**
- Now: build 319 asks iCloud for PARAGON's own folder. Files and Finder may then show a folder **PARAGON** in iCloud Drive. It is empty until a move. PARAGON does not use it before you move.

**4. Show in Files (iPhone and iPad).**
- Before: only the Mac had a button for the folder, **Show in Finder**.
- Now: **Settings › Vault** on the iPhone and the iPad has **Show in Files**. It opens the Files app at your notes folder. This is there for every folder, with or without a move. On the Mac, **Show in Finder** is as before.

**5. When PARAGON's folder cannot be reached, nothing is offered.**
- When iCloud is off on a device, or iCloud Drive › PARAGON cannot be reached, the row **Move to PARAGON's own folder…** is not shown. **Settings › Vault** then looks as in build 318.

### The offer

**6. Where you find it.**
- **Settings › Vault › Move to PARAGON's own folder…**. Under the row, a grey line says: "PARAGON can keep the notes in a folder of its own in iCloud Drive and open it by itself on every device. Nothing happens until you say so."
- A press opens the page **Move your notes to PARAGON's own folder**. Opening the page moves nothing.

**7. What the page says.**
- "PARAGON gets a folder of its own, iCloud Drive › PARAGON, and opens it by itself on your iPhone, iPad and Mac. You do not need to choose a folder again."
- "What happens: a backup copy is made and checked. Then your 125 notes, pictures and settings are copied, and every file is compared with its original. Only then does PARAGON switch." The number is your own number of notes.
- "Your old folder “PARAGON Vault” stays as it is. PARAGON adds one small text file to it that says where the notes went. You decide later when to delete it." The name is your own folder's name.
- "Reminders sync is paused during the move and goes on afterwards."
- Then the list of the devices that use your notes, 1 line each. For example: "Martin's Mac: PARAGON 319, this device" and "iPhone: PARAGON 319, seen 2026-11-14".
- When every device is ready, the last line says: "Move on one device only. The others follow by themselves." The buttons are **Cancel** and **Move my notes**. On the Mac, Escape is **Cancel**.

### When the move is refused

**8. A device has not opened build 319 yet.**
- The list shows it like this: "Another device: has not opened PARAGON 319 or newer yet, last synced 2026-11-10".
- The page says: "Open PARAGON 319 or newer once on every device first. A device with an older PARAGON would go on writing into the old folder." And: "PARAGON does not move the notes while a device is not ready: nothing written there would reach the new folder by itself."
- The main button is then **Check again**, not **Move my notes**. There is no way round this, on purpose.
- Which devices count: every device that has written its small file (point 1), and every device that synced with Reminders in the last 60 days. A device that did not sync for more than 60 days is not counted, so an old phone in a drawer does not block the move for ever.
- PARAGON asks the same question 1 more time when the move starts. If a device is not ready then, it says: "One of your devices has not opened PARAGON 319 or newer yet. It would go on writing into the old folder, so nothing was moved. Open PARAGON once on every device, then try again."

**9. Another device is moving the notes.**
- Only 1 device may move the notes at a time.
- When another device started a move less than 1 day ago and has not finished it, the page says, for example: "iPhone started a move on 2026-11-14 and has not finished it. Finish the move on that device, or try again tomorrow." The main button is **Check again**.
- When 2 devices press **Move my notes** in the same minute, both stop before the copy counts. The message: "iPhone is moving your notes too. Two devices must not move them at the same time, so this move stopped. Nothing has changed: your notes are where they were. Let that device finish, or try again tomorrow."

**10. The notes were moved already.**
- A device that has not yet seen that another device moved the notes cannot move them a second time. The message: "Your notes are already in that place: Martin's Mac moved them. Nothing was changed. PARAGON shows “Your notes have moved” here as soon as it has seen it."

**11. Other reasons, each in plain words.** In every one of these cases nothing was moved and your notes are where they were.
- iCloud cannot be reached: "PARAGON cannot reach iCloud Drive on this iPhone. Check that you are signed in to iCloud and that iCloud Drive is on for PARAGON, then check again." and "Nothing has changed." The button is **Check again**.
- The backup copy is not right: "The backup copy could not be confirmed, so nothing was moved."
- A file is still in iCloud and does not come: "2 files are still in iCloud and not on this device: … Wait until iCloud has brought everything, then try again."
- Too little room on the device: "Not enough room on this device: the copy needs 14 MB and 3.2 MB are free. Nothing was moved."
- iCloud is full: "iCloud is full, so the copy could not be sent to your other devices. Nothing has changed: your notes are where they were. Free some room in iCloud, then try again."
- iCloud is slow, or there is no connection: "iCloud has not taken 12 files yet (no connection, or iCloud is busy). Nothing has changed: your notes are where they were. Try again later; the copy made so far is kept and not made twice."
- Notes kept changing during the move: "The copy could not be checked because these files kept changing: … Nothing has changed. Try again when the other devices are quiet."
- The new folder holds files that PARAGON did not put there: "The new place already holds 3 files that PARAGON did not put there. Look at the folder first; nothing was moved."
- The notes folder holds something that is not an ordinary file, for example a link to another place: "The folder holds something PARAGON cannot copy safely: … Nothing was moved."
- A sync is running: "A sync is running. Try again when it has finished."

### The move, step by step

**12. What happens after Move my notes, in this order.**
1. Reminders sync is paused. The text you are writing is saved.
2. **Reading.** Every file in your notes folder is read. A file that is still in iCloud is fetched; PARAGON waits up to 20 seconds for each.
3. **The backup, outside the notes folder, first.** PARAGON makes a backup copy in the place of your second copy (**Settings › Second copy, outside the vault**). Then it checks the copy: every file in it must be the same as in your notes folder, nothing may be left out, and the number of notes must be the same.
4. **Room.** The device must have room for the copy and 20 MB more.
5. **The mark "being filled".** PARAGON writes a small mark into the new folder and waits until iCloud has it (up to 2 minutes). Then it checks that no other device has started a move.
6. **Copy.** Every file is copied: notes, pictures, PDFs, sketches, templates, and the hidden folder `.ams-para` with the settings, the Reminders memory, the backups inside the vault and the deleted notes.
7. **Check of every file.** Both folders are listed again and compared: the same number of files, the same size, and the same fingerprint for every file. A fingerprint is a short code made from the whole content of a file; 2 files with the same fingerprint are the same. A file that changed in between is copied again, in 3 rounds at most.
8. **Wait for iCloud.** PARAGON waits until iCloud has taken every file. It looks every 2 seconds, for 20 minutes at most.
9. **A last comparison.** Both folders are compared 1 more time. What you changed during the wait is copied and sent too, in 3 passes at most.
10. **The switch.** PARAGON writes the list of all files and the mark "complete" into the new folder. It adds the text file **PARAGON has moved these notes.txt** to the old folder. Then it opens the new folder, and Reminders sync goes on with the same memory, so no reminder is made twice.

**13. What you see during the move.**
- The page is called **Moving your notes**. It shows where the move stands: "Reading your notes: 212 files…", "Copying 87 of 412 files…", "Comparing copies and originals: 300 of 824 files…", "Sending to iCloud: 87 of 412 files…", "Finishing…". A bar fills.
- "Checking" counts each file 2 times, 1 time in each folder. So 412 files show as 824.
- Under it: "You can press Stop until the last step. Your notes then stay where they are." The button **Stop** is there until "Finishing…".
- The page cannot be swiped away while the move runs.

**14. The end of a move.**
- The page **Your notes are in PARAGON's own folder** says, for example: "125 notes, 412 files in all (14 MB): every one copied and checked." Then: "They are now in iCloud Drive › PARAGON. PARAGON opens that folder by itself on every device." Then: "Your old folder “PARAGON Vault” is as it was, plus one text file that says where the notes went. Keep it until you are sure." Then: "On your other devices PARAGON shows “Your notes have moved” and waits until iCloud has brought everything." Then: "Reminders sync goes on as before." The button is **Done**.
- **Settings › Vault** now says "PARAGON · in iCloud Drive".
- The text file in the old folder says in plain words where the notes went, on which day, and by which device. Please leave it there: it tells your other devices where the notes are.

**15. When a move is stopped halfway.**
- This covers: you press **Stop**, PARAGON is closed, the connection is lost, or one of the checks fails.
- The old folder is untouched. No text file was added. PARAGON goes on using the old folder, and Reminders sync goes on. The message after **Stop**: "The move was stopped. Nothing has changed: your notes are where they were."
- The new folder, iCloud Drive › PARAGON, keeps the files that were copied so far. It carries the mark "being filled" and no mark "complete". No device ever opens such a folder as your notes.
- These files are not removed by themselves. The next try from the same device goes on where it stopped: files that are already there and the same are not copied again.
- Another device may take the move over only after 1 day.

### On your other devices

**16. A bar at the top of the window.**
- Before: —
- Now: a device that still uses the old folder sees the mark of the move. A bar at the top of the window says: "Your notes have moved. Waiting for iCloud: 87 of 125 files." with the button **More…**. When everything has arrived: "Your notes have moved to iCloud Drive › PARAGON." with the button **Open…**.
- When iCloud Drive cannot be reached on that device: "Your notes have moved. PARAGON cannot reach the new place on this iPhone." with **More…**.
- In **Settings › Vault** the row **Your notes have moved…** opens the same page.

**17. The page Your notes have moved.**
- It says, for example: "On 2026-11-14 Martin's Mac moved them to iCloud Drive › PARAGON." and "Reminders sync is paused on this iPhone until it uses the new place too."
- While iCloud is still bringing the files: "Waiting for iCloud: 87 of 125 files are here. You can go on working; your changes come along." The only button is **Not now**.
- When everything is there: "Everything is here: 125 files. What you changed on this iPhone since the move comes along." The buttons are **Not now** and **Open the new folder**.
- The count leaves out the backups inside the vault and the deleted notes. A device does not wait for those.
- **Open the new folder** first brings along what this device changed in the old folder since the move (by the rules in point 20). Then PARAGON switches. It never copies all the notes a second time.
- The end page **Your notes are open in their new place** says, for example: "PARAGON now uses iCloud Drive › PARAGON on this iPhone, as on Martin's Mac." and "Nothing had changed on this iPhone since the move." and "Reminders sync goes on as before." The button is **Done**.

**18. Reminders sync is paused there until the device has followed.**
- From the moment a device sees that the notes have moved, it does not sync the old folder with Reminders. Otherwise 2 folders would both write to the same Reminders lists.
- PARAGON looks at the marks before every sync, also right after it starts. A mark that is there but still coming from iCloud pauses the sync too, until it can be read.
- A press on **Sync now** then shows: "Reminders sync is paused: your notes have moved to another folder."
- After **Open the new folder**, the sync goes on by itself.

**19. Files from the list that are not there.**
- It can happen that a few files from the list made at the move are not in the new folder, because you deleted or renamed them after the move. When at most 1 file in 10 is not there, and 4 looks 30 seconds apart agree, the page says, for example: "2 files from the list made at the move are not there; deleted or renamed since, it seems:" with up to 8 names, and offers **Open the new folder**.
- When more than 1 file in 10 is not there, PARAGON keeps waiting. That many files not there means iCloud has not finished.

### Changes in the old folder after the move

**20. Bring them over.**
- Before: —
- Now: every device that has moved or followed looks at the old folder when it opens your notes, and then 1 time an hour at most. When notes, pictures or other files of yours changed there after the move, a bar says: "3 files were changed in the old folder after the move." with the button **Look…**.
- The page lists the files (12 at most, then "and 5 more"). It says: "Another device still writes into “PARAGON Vault”: it has an older PARAGON, or has not opened the new folder yet." And: "Bring them over: a new note is copied; a note changed only there replaces the one here; a note changed in both places is kept twice. Nothing is deleted." The buttons are **Not now** and **Bring them over**.
- **The rules, file by file.**
  - New in the old folder: it is copied.
  - Changed in the old folder after the move, and not touched in the new folder: it replaces the one in the new folder. The replaced text is first kept in `.ams-para/Set aside by a move/`.
  - Changed in both folders: both are kept. The old folder's version is put beside the note, with "(conflict 2026-11-14 1412)" in its name.
  - Different in the old folder, but not changed after the move (an older copy, for example from a device that was offline): it never replaces your note. Both are kept, as above.
  - Deleted in the old folder: nothing is deleted in the new folder. The page says how many: "1 file was deleted there. It stays here."
- The old folder is only read. Nothing in it is changed.
- The end page **The changes are here** says what was done, for example "2 files new in the old folder: copied." and "The old folder was only read. If a device with an older PARAGON still writes there, update PARAGON on it."
- **Not now** hides the bar. It comes back when the list of changed files is a different one.

### Going back

**21. Go back to the old folder…**
- Before: —
- Now: on a device that uses PARAGON's folder, **Settings › Vault** says, for example: "Your old folder “PARAGON Vault” is still there, as it was on 2026-11-14. PARAGON only reads it." Under it is the button **Go back to the old folder…**. Both are shown only while that device can still reach the old folder.
- The page **Go back to the old folder** says: "PARAGON will use “PARAGON Vault” again and stop using iCloud Drive › PARAGON." Then: "What happens: changes waiting in the old folder are brought over, a backup copy is made and checked, then everything you have now is copied to the old folder and every file is compared." Then: "A file in the old folder that is replaced, or that you have deleted since, is set aside there, not deleted." Then: "Your other devices follow by themselves. iCloud Drive › PARAGON stays as it is." The buttons are **Cancel** and **Go back**.
- It is the same move in the other direction, with the same steps and the same checks. The page is called **Going back to the old folder**, and **Stop** works until "Finishing…".
- **Set aside, never deleted.** A file in the old folder that is replaced by a newer one, or that is no longer among your notes, is moved into `.ams-para/Set aside by a move/` and then a folder named by day and time. Nothing in the old folder is deleted.
- The end page **PARAGON is back in the old folder** says how many notes and files were copied and checked, and how many older files were set aside.
- The other devices then see "Your notes have moved" with the old folder's name, and follow the same way with **Open the new folder**.
- When a move back was started and not finished, a device in the old folder shows: "Martin's Mac is moving your notes back into this folder. Reminders sync is paused until that is done." If the notes are still complete in iCloud Drive › PARAGON, the bar offers **Open…** to go there.

### A new device, or a lost folder

**22. "I found your notes here — use them?"**
- Before: a device with no folder showed the welcome screen with **Choose a vault folder…**.
- Now: PARAGON looks into its own folder first, every 5 seconds, and writes nothing there.
- **Complete notes are there.** The welcome screen says **I found your notes here — use them?** and, for example, "iCloud Drive › PARAGON: 125 notes, last changed 2026-11-13." The buttons are **Use them** and **Choose a different folder…**.
- **The notes are still arriving.** "Your notes are in iCloud Drive › PARAGON and are still arriving on this iPhone: 87 of 412 files are here."
- **A move did not finish.** "A move into iCloud Drive › PARAGON was started on 2026-11-14 by Martin's Mac and has not finished. Finish it on that device; the notes are still in their old folder."
- **Nothing is there.** The welcome screen is as in build 318.
- A device that already uses PARAGON's folder opens it by itself. While it looks, it says "Opening your notes…". When iCloud has not brought the notes yet: "Your notes are in iCloud Drive › PARAGON, and iCloud has not brought them to this iPhone yet. PARAGON is waiting and opens them when they are here." When iCloud is off: "PARAGON cannot reach its folder in iCloud Drive on this iPhone. Check that you are signed in to iCloud and that iCloud Drive is on for PARAGON."
- PARAGON's own folder is only ever opened as your notes when it carries the mark "complete". PARAGON never sets up new, empty notes there.

### Settings, backups, Siri

**23. Settings › Vault, in PARAGON's own folder.**
- Before: "PARAGON Vault · in iCloud Drive", **Choose folder…**, **Show in Finder** (Mac), **Close vault**.
- Now: "PARAGON · in iCloud Drive", and the line "PARAGON keeps your notes in its own folder, iCloud Drive › PARAGON, and opens it by itself on every device." Then **Show in Files** (iPhone and iPad) or **Show in Finder** (Mac), and the way back (point 21). **Choose folder…** and **Close vault** are as before.
- If you choose PARAGON's own folder by hand with **Choose folder…**, PARAGON knows it and treats it as its own folder.

**24. Backups and restore leave the marks of a move alone.**
- The files a move writes (`.ams-para/move/`, **PARAGON has moved these notes.txt**, and `Set aside by a move`) are not part of any backup copy, and a restore never writes them. So a backup made in one folder cannot tell your devices that the notes are in another folder.
- The backup made before a move is an ordinary copy in the place of your second copy. You find it under **Restore from the outside copy…** like the others.

**25. Siri and Shortcuts.**
- A device that uses PARAGON's folder opens the notes a moment after the start. When Siri or a Shortcut starts PARAGON in the background, PARAGON now waits up to 10 seconds for the notes to open before it answers.

### Obsidian and other apps

**26. Reading is fine. Please do not write during a move.**
- Obsidian and other apps may open and read iCloud Drive › PARAGON, as they read your folder today.
- During a move, please do not let another app write into the old folder or the new folder. A file that changes during the move is copied again, and after 3 rounds the move stops.
- Nothing was built for other apps in this build. PARAGON does not stop them.

### What this build does not solve

**27. Said plainly.**
- A note that you deleted before the move, and that still exists in the old folder of a device that was offline, comes back when that device follows. PARAGON sees it as a new note there and copies it.
- A device with an older PARAGON keeps syncing the old folder with Reminders. Ticks reach the new folder through Reminders. Note text does not, until you press **Bring them over**. This is why every device must open build 319 first.
- A device with an older PARAGON that synced in the last 60 days blocks the move. There is no way round, on purpose.
- PARAGON knows your other devices only by their small file (point 1) or by their Reminders sync. A device with an older PARAGON that never synced with Reminders is not seen.
- Apple gives apps no way to ask how full iCloud is. PARAGON finds out by waiting for iCloud to take the copy. When it gives up, nothing has changed.
- A device that was set up from a backup of the device may open PARAGON's folder before every note has arrived. Notes still on their way look missing until they are there.
- The rule "only 1 device moves at a time" needs iCloud to bring the other device's mark in time. This cannot be proven without 2 real devices.

### Not yet tried with real iCloud

Everything in this build was tried with ordinary folders on a Mac that stood in for iCloud, and with test notes. 16 small data tests cover the rules. On a simulated iPhone, with test notes, these were seen: the page with the offer, a whole move of 38 files, a start that opened PARAGON's folder by itself, the bar for a file changed in the old folder, and the move back. The pages were seen only in part.

These things only real devices with real iCloud can show. This is why we try a throwaway set of notes first.

- **The folder itself.** Does **PARAGON** appear in iCloud Drive, in Files and in Finder?
- **The row in Settings.** Is **Move to PARAGON's own folder…** there on the TestFlight build? If it is missing on every device, the build cannot reach iCloud, and I must fix that first.
- **The list of devices.** Does each of your devices show with "PARAGON 319" after you opened it 1 time?
- **How long iCloud takes.** The wait "Sending to iCloud", and the count "Waiting for iCloud: 87 of 125 files" on the second device.
- **"iCloud is full" and no connection.** These messages were only tried with a stand-in.
- **The second and third device.** The bar, **Open…**, **Open the new folder**, and that nothing is doubled in Reminders afterwards.
- **2 devices at the same time.** The stop when both press **Move my notes**.
- **Show in Files** on the iPhone and the iPad.
- **Files in the old folder that the iPhone has given back to iCloud** to save room: are they fetched again for the look at the old folder?
- **A new install** that finds the notes: "I found your notes here — use them?".
- **Go back to the old folder…** with real iCloud.
- All pages by day and at night, on the iPhone, the iPad and the Mac.

## Build 318 · 13 November 2026

**PARAGON now takes pictures and PDFs from other apps, a goal can follow a number, and the screen moves quietly when something changes.** This is round 9 of the premium review, third part. The parts before were builds 316 and 317. This build has 3 new things. (1) On the iPhone and the iPad you can share up to 20 pictures and PDFs into PARAGON, and the Mac gets PARAGON in its Share menu. A note shows the picture itself and shows a PDF as a row; both open large. (2) A goal with a date can carry a number, with **Start**, **Target**, **Now** and a **Unit**, a bar, a per cent and a small curve. (3) Movement, your pick "Quick and quiet": a ticked task fades and the list closes up, a group folds in 0.2 seconds. Every movement takes between 0.15 and 0.35 seconds. No button was moved and no screen was put in another order.

**Before (build 317).**
- **Share › PARAGON** on the iPhone and the iPad took only text and links. For a photo, a screenshot or a PDF, PARAGON was not in the share sheet at all.
- The Mac had no PARAGON in its Share menu.
- A picture showed inside the text in **Edit** only. In **Read** you saw only its words. A link to a PDF was plain text everywhere.
- On the Mac you could drag pictures from Finder onto a note, but not PDFs.
- The second copy outside the vault held notes, settings, pictures and sketches, but no PDFs.
- A goal had a **Measure**, 1 line of words. Its per cent came only from the ticked tasks of its projects. "Weigh 82 kg" or "Save 100 000 kr" could not show where the number stands.
- Almost nothing moved. A ticked task was gone in the same instant and the rows under it jumped up. A group opened and closed in 1 jump. Only **Quick capture** listened to the device's **Reduce Motion** switch.

**Please read: some of this could not be tried on a real iPhone or Mac.** It was built and tested with test notes on a Mac and on a simulated iPhone. The part **After the designer's look.** A strict designer looked at the new screens on the iPhone and fixed these before the upload:
- A goal's page: the number words were cut ("86,5 of 82…"). Now they always show whole, and on the iPhone the bar has its own line. **Update…** is 32 points high on the iPhone (it was 21).
- All bars for a goal are now the same drawn bar, on the goal's page and in the weekly review. Per cent is written with a space: "65 %".
- The **Set a number…** window: the hint is one short line, "The target may be lower than the start.", and the button has its own mark, a small curve.
- The **Update…** window no longer covers the number, and its **Cancel** has the goal's colour.
- A PDF row inside a note you are editing was 3 times too big (156 points) and cut off. Now it is 52 points.
- **Inbox › Notes**: the names of shared pictures and PDFs stand in one line. The share sheet's **Save** is a full green button.
- Weekly review on the iPhone, the goals step: the marks have their words again.
- Sharing 2 pictures from Photos into PARAGON was tried from start to end on a test phone, and it worked.

**Not yet tried on a real iPhone or Mac**, at the end of this entry, lists what only a real device can show. Please try those things and tell me what you see.

### Pictures and PDFs

**1. Share pictures and PDFs into PARAGON (iPhone and iPad).**
- Before: PARAGON was in the share sheet for text and links only.
- Now: PARAGON is in the share sheet for pictures and PDFs too, from Photos, Files, Mail, Safari, or for a screenshot. You can share up to 20 files at a time.
- The sheet shows each file with a small picture, its name, and "Picture" or "PDF" with its size. Under them is the field **A few words (optional)** and the choice **Save to**: **Inbox** or **Today's note**. **Inbox** is chosen at the start. The buttons are **Cancel** and **Save**, as before.
- A grey line in the sheet says: "Filed into your vault the next time PARAGON opens: pictures into the Pictures folder, PDFs into Attachments, with a line in the note. Until then they wait on this device."
- **What PARAGON keeps.** Pictures of the kinds `png`, `jpg`, `jpeg`, `heic` and `gif`, and `pdf` files. A picture of another kind (WebP, TIFF and others) is kept as a JPEG, its longest side 3000 pixels at most. Any other kind of file is left out, and the sheet says so in red: "“name” was left out: PARAGON keeps pictures and PDFs."
- **More than 20.** The first 20 are taken. The sheet says, for example: "PARAGON takes 20 files at a time. 3 more were left out."
- **The switch As note, not task** is hidden when you share files. A share with files is always lines under **Notes**, never a task.

**2. Where the files are kept, and the line that is written.**
- Pictures go into the folder `Pictures/` in your vault. This is the folder that dropped and pasted pictures already use.
- PDFs go into a new folder, `Attachments/`, in your vault.
- PARAGON writes 1 line for each file under the heading **Notes** in the **Inbox** (or in today's note). If the note has no `## Notes` heading, PARAGON makes it.
- The line for a picture: `- ![Picture](Pictures/IMG_0412.heic)`. With your words: `- ![Receipt Clas Ohlson](Pictures/IMG_0412.heic)`.
- The line for a PDF: `- [Invoice.pdf](Attachments/Invoice.pdf)`. With your words: `- [Pay before Friday](Attachments/Invoice.pdf)`.
- This is standard markdown, so Obsidian shows the picture and the link too. A space in a file name is written `%20`.
- Your words go on the first file only. For a picture they are its caption. For a PDF they are the name that is shown.
- When a web link was shared together with the files, your words and the link become a line of their own first. The file lines follow, without words.
- **The file name** is the name the other app gives, made safe. These characters are taken out: `/ \ : * ? " < > | [ ] ( ) # ^ %` and line breaks. The name is 80 characters at most before the ending. A file with no name of its own is called, for example, `Shared 2026-11-13 101500.png`.
- **Nothing is ever written over a file you already have.** If the name is taken, the new file gets ` 2`, then ` 3`, and so on: `IMG_0412 2.heic`. Capital and small letters count as the same name. A file that iCloud has not sent to this device yet counts as taken too.

**3. When PARAGON is closed, and when iCloud is slow.**
- The share sheet never writes into your vault. It puts a copy of each file in a waiting place on the device. PARAGON itself files them the next time it comes to the front, or when it starts.
- **PARAGON is not open.** The files wait on the device, as long as needed.
- **iCloud is slow.** If the **Inbox** (or today's note) is still coming from iCloud, PARAGON copies nothing. The files keep waiting and PARAGON tries again the next time it comes to the front. The message at the foot of the screen says, for example, "2 filed, 1 kept for later".
- **The order is safe.** PARAGON copies the files into the vault, writes the lines, and saves the note. Only then does it remove the waiting copies. If the note cannot be saved, the new copies are taken out again and the whole share waits for the next try.
- **PARAGON is closed while it files.** The waiting shares are filed 1 at a time. A share is struck from the waiting list only when it is in its note. If PARAGON is stopped half-way, the next start picks up the rest. At worst, the 1 share that was being filed at that moment is written twice. This rule now holds for shared text and links as well.
- **A share with files is never written twice.** Pressing **Save** 2 times in the sheet writes 1 share only.
- **Cancel** in the sheet removes the copies made for that share. Copies left by a sheet that was closed half-way are cleared by PARAGON when they are 1 day old.
- If the waiting place cannot be reached, the sheet says: "PARAGON’s shared folder is not available. Open PARAGON once and try again." **Save** is then off.

**4. Pictures and PDFs in the Inbox.**
- Before: a line under **Notes** in the **Inbox** was only words, with the button **Make task** and the bin.
- Now: a shared picture shows as a small square picture. A shared PDF shows its first page, its name and its number of pages. A press opens it large.
- Such a row has the bin but no **Make task** button. The bin removes the line only. The file stays in its folder. PARAGON never deletes a file from the vault here.

**5. Pictures and PDFs in a note.**
- Before: in **Read** a picture was only its words, and a link to a PDF was plain text.
- Now, in **Read**: a line that is 1 picture shows the picture, at most 420 points wide and 260 points high, with its caption small under it. A press opens it large, in Apple's Quick Look.
- Now, in **Read**: a line that is 1 PDF shows a row with the first page small, the name, and "PDF · 3 pages". A press opens it in Quick Look.
- Now, in **Edit**: a link to a PDF is drawn as the same row inside the text, 52 points high and up to 340 points wide. A press opens it in Quick Look. Pictures in **Edit** are unchanged.
- The second line of a PDF row says "PDF · 1 page" or "PDF · 3 pages". When you gave the PDF your own words, the file name follows.
- **Not on this device yet.** The row says **On its way from iCloud** and PARAGON asks iCloud for the file. A press says: "“name” is still on its way from iCloud. Try again in a moment." When the file is gone, the row says **This file is not in the vault**.
- Quick Look gets a copy of the file. Nothing you do in Quick Look can change the file in your vault.
- A PDF row has no picture menu. **Caption…**, **Copy words**, **Show words** and **Make tasks** stay for pictures only.
- Not built: on paper and in **Share… › As PDF**, a picture line or a PDF line prints as its words and its file name, without the image.

**6. PARAGON in the Mac's Share menu.**
- Before: the Mac had no PARAGON in the Share menu.
- Now: PARAGON is in the Mac's Share menu for text, links, pictures and PDFs, for example in Safari, Finder, Preview and Photos.
- A small window opens with the words field, the files, and **Save to**: **Inbox** or **Today's note**. The buttons are **Cancel** (Escape) and **Save** (Return, full colour).
- PARAGON on the Mac files the share the next time it comes to the front. Everything in 2 and 3 holds on the Mac too.
- If PARAGON is not in the Share menu, it may need a tick first. See **Not yet tried on a real iPhone or Mac** below.

**7. Drag a PDF onto a note (Mac).**
- Before: only pictures could be dragged from Finder onto a note.
- Now: a PDF can be dragged onto a note too, or pasted as a file. It is copied into `Attachments/` and the link is written where you dropped it. The file in Finder stays where it was.
- Changed: a dropped picture now gets the safe file name as well. Before, a name with brackets, like `Scan (1).png`, broke the link.

**8. Backups: the outside copy now holds PDFs.**
- Before: the **Second copy, outside the vault** held notes, settings, pictures and sketches.
- Now: it holds PDFs too. A PDF that did not change is taken over from the last copy, like a picture.
- Said honestly: the backups inside the vault still hold notes only. They hold no pictures and no PDFs. That is unchanged and on purpose, because they would grow too big. Your pictures and PDFs are protected by the outside copy, and by iCloud.

### Goals with a number

**9. A goal can have a number: Set a number….**
- Before: a goal had only the **Measure**, 1 line of words.
- Now: a goal with a date can also carry a number. In the goal's header, beside **Set a measure…**, is the new button **Set a number…**.
- It opens a small window with 4 fields: **Start**, **Target**, **Now** and **Unit**. The unit is your own word: km, kg, kr, pages. The buttons are **Cancel** and **Save**. On the Mac, Return is **Save** and Escape is **Cancel**.
- An empty **Start** means 0. An empty **Now** means the same as **Start**. **Save** is off while **Target** is empty or a field does not hold a number. The unit is 16 characters at most.
- When the goal has a number, the button says **Edit number…**. The window then also has **Remove**. It asks first, and the button to confirm says **Remove the number and its history**.
- The **Measure** stays as it is. The number is extra. A goal without a number looks exactly as before.
- An aspiration gets no number, because you never finish an aspiration.

**10. Update…: 1 press when the number changes.**
- Now: on the goal's page, under the header, a bar in the goal's colour shows the number, with words like "86.5 of 82 kg" and the per cent. At the right end is the full-colour button **Update…**.
- **Update…** opens a small window with 1 number field, the unit beside it, **Cancel** and **Save**. The new value is saved with today's date.
- A second update on the same day replaces that day's value. Saving the same value again on the same day writes nothing.
- On the iPhone the field opens the number pad. A comma and a dot both work: "86,5" and "86.5". Spaces between thousands work: "100 000".

**11. The bar, the per cent and Reached.**
- Per cent = how far **Now** has come from **Start** to **Target**. Start 90, target 82, now 86: that is 50 %.
- The per cent never says "100 %" before the target is met; it says "99 %". It never says "0 %" when the number has moved the right way; it says "1 %".
- When the target is met or passed, the bar is full, the per cent says the real number, for example "113 %", and a small mark **Reached** stands beside it.
- A mistyped giant number can no longer stop the app. The per cent is held at 1 000 000 000 % at most.

**12. Targets that go down.**
- A target lower than the start works the same way. Start 90 kg, target 82 kg: every kilo down fills the bar.
- Moving the wrong way (92 kg) shows 0 % and an empty bar. It never shows a minus number.

**13. The curve.**
- Under the bar a small hand-drawn curve shows every update, the oldest on the left. The newest value has a dot. The target is a dashed line.
- Under the curve 1 quiet line says, for example: "From 90 kg · last update 2026-11-13 · 3 updates".
- With fewer than 2 values there is no curve. The line then ends with "press Update… when the number changes".
- The curve keeps up to 120 days of updates. Over that, the oldest go, but the very first value stays.

**14. Where the number shows.**
- The goal's page: the bar, the words, the per cent, the curve and **Update…**.
- The **Goals** list: a goal's row gets a third line, with the bar only and the value now ("86.5 kg").
- The **Weekly review**, the goals step: the number's bar with "86.5 of 82 kg" and the per cent, beside the bar for the projects.
- Not on the **Map** and not in the chain under an aspiration. There was no room without crowding.
- Goals still never go to Reminders. Nothing changed there.

**15. The number is plain text in the goal's note.**
- The number lives in the goal note's settings block, as 5 plain lines: `number_start`, `number_target`, `number_current`, `number_unit` and `number_history`. You can read and change them by hand, in PARAGON or in Obsidian.
- In the file a number has a dot for decimals and no spaces: `86.5`, `100000`. On screen PARAGON uses your device's own way: "86,5" and "100 000" on a Swedish device.
- **Remove** takes out these 5 lines and nothing else.
- Fixed before the first upload: the fields of **Edit number…** are filled without a sign between the thousands ("100000"). On a device set to an American or British region, "100,000" would have been read back as 100. On a Swedish device this did not happen.

### Movement: Quick and quiet

Your pick in the review was "Quick and quiet". One rule holds for all of it: a movement shows what changed, and it never decorates. Nothing bounces, glows or celebrates. The note is always written first, at once. The movement only draws what has already happened.

**16. Ticking a task: 0.25 seconds.**
- Before: the circle jumped from empty to filled, the row was gone in the same instant, and the rows under it jumped up.
- Now: the row fades out and the list closes up in 0.25 seconds.
- Where a ticked task stays on the screen (a note's **Tasks** box, **Done**), the circle fills in 0.2 seconds and the words go grey in 0.2 seconds.
- Where: every list with tasks. **Today**, **All actions**, **Inbox**, **Start the day**, **Plan the day**, **Close the day**, and a note's **Tasks** box.
- Safety: a second press on a row that is fading away does nothing. A repeating task is never ticked 2 times by it.

**17. A row that leaves or moves: 0.25 seconds.**
- Before: the row jumped away.
- Now: the row fades out where it was and the list closes up, in 0.25 seconds. A row that moves to another group on the same screen fades in there.
- Where: moving a task to another day, deleting an Inbox line, **Next action** on and off, moving a task to another note, and the 2 buttons on **Today** that move every overdue task to today or to tomorrow.

**18. A new line: 0.25 seconds.**
- Before: the new line was suddenly there.
- Now: the list makes room and the line fades in where it lands, in 0.25 seconds.
- Where: **Quick capture**, **Add to Inbox**, a new task or sub-task in a note.

**19. Folding a group: 0.2 seconds.**
- Before: a group opened and closed in 1 jump, and the small arrow jumped from right to down.
- Now: it opens and closes in 0.2 seconds, and the arrow turns with it.
- Where, on **Today**: **Calendar**, **From today's note**, **Next actions**, **Overdue**, **Due today**, **Important, no date**.
- Where, in a note: **Tasks**, **Linked notes**, the settings block, **Pictures**, **Hide finished**.
- Where, elsewhere: the Inbox's groups; an area's projects; **Today's calendar events** in **Start the day**; the steps of the **Weekly review**; **Last 12 weeks** in **Done**; the finished and dropped goals, a chain, and **All of them** in **Goals**; a tag in **Tags**; **Show the boxes / Hide the boxes** and **Saved searches** in **Search**; **Filter** in **All actions**; the details under **Version** in **Settings**; the month in **Calendar** (the **Month** button).

**20. Switching the pages of a window: 0.2 seconds.**
- Before: the page was swapped in 1 jump.
- Now: the 2 pages fade into each other in 0.2 seconds.
- Where: **Date · Deadline · Repeat** in a task's date window; **Day · Week · Month · Notes** in **Calendar**; **Actions | Waiting for** in **All actions**; **How it works | What's new** in the Mac's Help window.

**21. The focus timer's bar: 0.25 seconds.**
- Before: the bar was suddenly there when a clock started and suddenly gone at **Stop**. The page above it jumped.
- Now: it comes up from the foot of the screen in 0.25 seconds and goes back down in 0.25 seconds. The page above makes room in the same time.

**22. Progress bars and the sync ring: 0.35 seconds.**
- Before: a goal's bar and a project's small bar jumped to the new value. The sync ring filled in 0.4 seconds.
- Now: both bars fill to the new value in 0.35 seconds. The sync ring fills in 0.35 seconds.
- Unchanged: the ring turns once a second while a sync runs. With **Reduce Motion** on, it does not turn.

**23. Small controls: 0.15 seconds.**
- The buttons with 2 states (**Note**, **Month**, **Hide finished**, **All of them** and others) fade between on and off in 0.15 seconds. Before, they jumped.
- The filter chips in **Search** and the cards on the **Map** take 0.15 seconds. Before, they had 3 different numbers: 0.18, 0.15 and 0.12 seconds.

**24. The message at the foot of the screen: 0.2 seconds.**
- Unchanged to the eye: "1 task moved." or "Deleted …" with **Undo** slides up in 0.2 seconds, as before. With **Reduce Motion** on, it only fades.

**25. Reduce Motion is respected everywhere.**
- Before: only the flying tray of **Quick capture** listened to it.
- Now: with **Reduce Motion** on, nothing slides, grows or turns anywhere in PARAGON. The screen changes at once, as it did before this build. Only the message at the foot of the screen still fades in and out.
- Where the switch is. iPhone and iPad: **Settings › Accessibility › Motion › Reduce Motion**. Mac: **System Settings › Accessibility**, the switch **Reduce motion**.

**26. Not animated, on purpose.**
- The Mac's sidebar with its groups and sub-areas, the groups of the **Projects** list, and the **Templates** list. They stay as they are.
- Showing and hiding the note beside a goal or a day (the **Note** button). A whole editor would slide, and that would be noise.
- Text while you type in a note. Never.
- The line through a ticked task appears at once. Only the colour fades.
- No new taps you can feel. The 1 soft tap when a task is ticked (build 303) is unchanged.
- No row waits before it leaves. A ticked row on **Today** fades at once; it does not first show its filled circle.

### Safety, fixed before the first upload

**27. Smaller fixes inside this build.** None of these was ever on TestFlight in the old form.
- A picture of a kind PARAGON does not keep (WebP, TIFF) is turned into a JPEG 1 at a time in the share sheet, not several at once. The sheet has little memory; 20 big pictures at once could have ended it.
- A number of 16 digits or more was written to the goal's note with a dot at its end. Now it is written without.

### Not yet tried on a real iPhone or Mac

These things cannot be shown by a test on the Mac or by a simulated iPhone. Please try them and tell me what you see.

- **PARAGON in the Mac's Share menu.** This could not be tried at all before TestFlight: only the TestFlight build can share on the Mac. In Safari or Finder, choose **Share** and look for PARAGON. If it is not there, it may need a tick: open **System Settings**, go to **General**, then **Login Items & Extensions**, and look for PARAGON under the **Sharing** extensions. The words can differ a little between macOS versions. Then share 1 picture and 1 PDF, bring PARAGON to the front, and look in the **Inbox**.
- **Ticking tasks in the Mac's Today list.** The Mac was only built, never seen moving. Tick 2 or 3 tasks on **Today**: does each row fade and the list close up, without a jump? Does a quick second click do nothing?
- **Share from Photos, Files and Mail on the real iPhone.** Share 1 photo, then several, then 1 PDF. Is PARAGON in the share sheet? Are the files in the **Inbox** under **Notes** after you open PARAGON, and do they open large?
- **Slow iCloud.** The rule "kept for later" was tested with test files only, not with real iCloud.
- **Drag a PDF from Finder onto a note** on the Mac, and open it with a press.
- **A goal's number.** **Set a number…**, **Update…**, the bar and the curve on the real iPhone and on the Mac, by day and at night. Does the number pad come up on the iPhone?
- **Movement not seen on any screen yet:** the focus timer's bar coming up and going down; the progress bars filling; the pages of a task's date window; the pages of **Calendar**; everything on the iPad; night colours; and **Reduce Motion** switched on.
- Seen on the simulated iPhone were: folding **Due today**, a tick on **Today**, a tick in **All actions**, **Actions | Waiting for**, a tick inside a note, and a captured line arriving.

## Build 317 · 13 November 2026

**PARAGON now works outside its own window: Siri and Shortcuts, the system search, a tick on the widget, the Lock Screen, and the focus timer on the Lock Screen.** This is round 9 of the premium review, second part. The first part was build 316. This build has 6 new things and 1 safety rule. PARAGON gets 6 actions for Siri and the **Shortcuts** app. Your notes are found by the search of the iPhone, the iPad and the Mac. You can tick a task on the **Today's actions** widget. The iPhone gets a Lock Screen widget, **Due today**, in 3 shapes, and the **Today's plan** widget. The focus timer shows on the Lock Screen and in the Dynamic Island, with **Pause**, **Go on** and **Stop**. No button was moved and no screen was put in another order.

**Before (build 316).**
- PARAGON gave nothing to Siri and nothing to the **Shortcuts** app. The only way in from outside was a typed link.
- The search of the iPhone and the Mac (Spotlight) did not find your notes. You had to open PARAGON first.
- A widget only showed things. To tick a task you had to open PARAGON.
- There was no PARAGON widget for the Lock Screen.
- **Today's plan** was a widget for the Mac only. The iPhone had 3 widgets.
- On the iPhone the running focus timer showed only inside PARAGON, plus 1 notification when the planned time was up.

**Please read: some of this could not be tried on a real iPhone.** These things were built and tested with test notes on a Mac and on a simulated iPhone. Siri, the Lock Screen, the Dynamic Island and widgets on a real Home Screen can only be tried on a real device. The part **Not yet tried on a real iPhone**, at the end of this entry, lists them. Please try them and tell me what you see.

### Siri and Shortcuts

**1. Six actions for Siri and the Shortcuts app.**
- Before: PARAGON had no actions. From another app you could only use the link `amspara://capture?text=…`.
- Now: PARAGON has 6 actions. You set up nothing. They are in the **Shortcuts** app under PARAGON, in the system search, and Siri understands them. You can also put one on the Action Button, on the Home Screen, or into a longer shortcut of your own.
- It works on the iPhone, the iPad and the Mac.
- Each phrase must have the name PARAGON in it. That is Apple's rule: the name is what Siri listens for.

The 6 actions and the phrases to say:

- **Add to Inbox**. Say "Add to PARAGON". Also: "Add to PARAGON Inbox", "Add to Inbox in PARAGON", "Add a task to PARAGON", "Capture in PARAGON". PARAGON does not open.
- **What Is Due Today?** (its tile says **Due Today**). Say "What is due today in PARAGON". Also: "What is due in PARAGON", "What is due today PARAGON", "PARAGON what is due today". PARAGON does not open.
- **Open Today**. Say "Open Today in PARAGON". Also: "Open PARAGON Today", "Show Today in PARAGON". PARAGON opens on **Today**.
- **Start the Day**. Say "Start the day in PARAGON". Also: "Start my day in PARAGON", "Start the day with PARAGON". PARAGON opens on **Start the day**.
- **Close the Day**. Say "Close the day in PARAGON". Also: "Close my day in PARAGON", "Close the day with PARAGON". PARAGON opens on **Close the day**.
- **Start Focus**. Say "Start focus in PARAGON". Also: "Start a focus in PARAGON", "Start the focus clock in PARAGON", "Focus with PARAGON". PARAGON does not open.

**Add to Inbox, in detail.**
- Siri asks "What do you want to add?" when you gave no words. Your words become 1 task in the **Inbox**.
- In the **Shortcuts** app the action has 2 fields: **Text** and **Day**. **Day** is a date without a time. You may leave it empty.
- `>2026-11-14`, `>2026-11-14T14:00`, `!`, `!!`, `!!!` and `#tags` in the words work as in **Quick capture**. If the words already have a `>` date, that date wins over **Day**.
- A date in plain words ("tomorrow") is not read here. Use **Day**, or the `>` date.
- The answers: "Added to your Inbox." With a date: "Added to your Inbox, for 2026-11-14." With a time: "Added to your Inbox, for 2026-11-14 14:00."
- When the Inbox cannot be reached now (no vault is open on this device, or the Inbox is still coming from iCloud), the words are kept, and PARAGON puts them into the Inbox the next time it sees your notes. The answer is then: "Saved. It goes into your Inbox the next time PARAGON opens your notes."
- The task is counted in "caught today", like any capture.
- Safety: the action runs inside PARAGON itself. The system starts PARAGON quietly in the background when it is not running. There is no second program that writes your Inbox, so 2 writers can never meet in the same file.

**What Is Due Today?, in detail.**
- It says 1 sentence and shows a short card. It uses the same tasks as **Due today** and **Overdue** on **Today**. Tasks in work notes are never in it.
- Nothing due: "Nothing is due today."
- 1 task: "One thing is due today: Call the bank at 14:00."
- 2 or 3 tasks: "3 things are due today: A, B and C."
- More than 3: the first 3 names, then the rest as a number: "7 things are due today: A, B, C, and 4 more."
- A task with a time is read with "at 14:00". `#tags` are not read out.
- Overdue tasks add a second sentence: "One more is overdue." or "2 more are overdue." With nothing due today it is "One thing is overdue." or "2 things are overdue."
- If notes are still coming from iCloud, it adds: "2 notes are still coming from iCloud, so this may not be everything."
- The card: the words **Due today** with the sun mark in the colour of **Today**, and the date at the right. Then up to 5 tasks. Each has an empty round box, the task's words, the name of its note in small grey, and its time at the right. A grey line under them says, for example, "and 2 more · 1 overdue".
- In a longer shortcut, the action gives the list of task names to the next action.

**Open Today, Start the Day, Close the Day, in detail.**
- They open PARAGON. With no vault open they say: "PARAGON has no notes folder open. Open PARAGON and choose your folder first."
- If another screen is open in PARAGON at that moment, **Start the day** or **Close the day** waits until you close that screen. Nothing you typed is thrown away.
- On the Mac the main window comes to the front. If it was closed, it opens.

**Start Focus, in detail.**
- In the **Shortcuts** app the action has 1 field, **Task**. You may leave it empty. The list it offers: tasks due today and overdue first, then the next action of each project. You can search for any open task by its words. Tasks in work notes are never offered.
- With no task, PARAGON picks in this order: (1) the block of today's plan that runs now, (2) the first task due today, (3) the next block of today's plan. With none of the 3 it says "Nothing is planned or due today. Choose a task to focus on." and starts nothing.
- It is the same clock as after **Focus on this**: the bar in the app, the clock in the Mac menu bar and the notification at the planned end all follow. A clock that runs on another task is stopped first and its time is written under **Worked**, as before.
- On the iPhone and the iPad the timer shows on the Lock Screen and in the Dynamic Island at once (see 6).
- The answers: "Focus started on Call the bank, 45 minutes planned." The minutes are said only when the task or block has a time. Already running on the same thing: "The clock is already running on Call the bank." The task was ticked or deleted: "That task is no longer open in PARAGON." PARAGON is asking about a stopped clock: "PARAGON is asking about the clock you stopped. Answer that first."

**New in Settings: Siri and Shortcuts.**
- **Settings** has a new part **Siri and Shortcuts**, after **Quick capture**.
- It has 6 rows. Each row names an action and the first phrase to say: **Add to Inbox**, **Due Today**, **Open Today**, **Start the Day**, **Close the Day**, **Start Focus**, spelled like their tiles in the Shortcuts app. On the iPhone each row has the action with its phrase under it in small grey.
- Under the rows is a button that opens the **Shortcuts** app. On the iPhone and the iPad it is Apple's own **Shortcuts** button. On the Mac it is **Open Shortcuts**.
- One grey line says: "Say one of these to Siri, or find the same six actions in the Shortcuts app and in the system search. Add to Inbox and What is due today answer without opening PARAGON."
- The tiles in the **Shortcuts** app are purple. Their pictures are Apple's own symbols. Apple allows no other picture on a tile, so the hand-drawn marks cannot be used there.

### System search

**2. Your notes are in the search of the iPhone, the iPad and the Mac.**
- Before: the system search (Spotlight) did not know your notes.
- Now: swipe down on the Home Screen, or press ⌘Space on the Mac, and type a few letters. PARAGON's notes are in the results.
- Each result shows the note's title. Under it are the part and the first words of the note, for example "Project · Call the bank about travel money · Book the cabin".
- Each result has a small coloured tile with the part's hand-drawn mark in white: green with a flag for a project, pink with 4 dots for an area, blue with books for a resource, gold with a target for a goal, a star for an aspiration, a calendar for a daily or weekly note, a tray for the Inbox, and grey with a box for the Archive.
- A press on a result opens that note in PARAGON.
- What is found: projects, areas, resources, goals, aspirations, daily notes, weekly notes, the Inbox and archived notes. An archived note says "Archive". You can also find a note by its tags.
- Never found: work notes, conflict copies, deleted notes, templates and snippets.
- The first words are at most 300 characters. Headings, empty lines, pictures and task boxes are left out. `[[Health]]` reads "Health".
- A daily note is named like "Friday 2026-11-13". A weekly note is named like "Week 46 · 2026".
- The list keeps itself current. 2 seconds after a change to your notes, only the changed notes are handed over, and notes that are gone are taken out. This also holds for changes that come from iCloud.
- While notes are still coming from iCloud, nothing is taken out of the search. A note that is not here yet is not a deleted note.
- The list is built from nothing when: a new version is installed, you open another vault, you turn the switch on, or you press **Build the list again**.
- If a result's note no longer exists, PARAGON opens and says "PARAGON could not find that note. It may have been moved or deleted."
- Safety: building the list never reads or writes a file in your vault. It uses the notes PARAGON already holds in memory. The list stays on this device. Each device builds its own.

**New in Settings: System search.**
- **Settings** has a new part **System search**, after **Siri and Shortcuts**.
- The switch **Show notes in system search** is on when you install the build. Turn it off and every PARAGON note is taken out of the system search at once. Turn it on and the list is built again from nothing.
- The row **Notes in it** shows the number, for example "1204". During the first pass it says "Building…". During an update it says "1204, updating…". With the switch off it says "None". With no vault open it says "No vault open".
- The button **Build the list again** empties PARAGON's part of the system search and builds it anew. Use it when the search shows something old.
- If you turn the switch off while the list is being built, the building stops, and what was already handed over is taken out again.
- Closing the vault empties PARAGON's part of the system search.

### Widgets

**3. Tick a task on the Today's actions widget.**
- Before: the widget only showed the tasks. A press opened the note.
- Now: on the **Today's actions** widget, in the medium and the large size, each line starts with a tick circle. The circle has the colour of the task's kind of note. It works on the iPhone, the iPad and the Mac.
- Press the circle: the line is ticked at once. The circle is ticked and the words turn grey with a line through them.
- Press the rest of the line: its note opens, as before.
- Press a ticked circle again: the tick is taken back. This works until PARAGON has written the tick.
- The small size has no tick circle. The whole small widget opens **Today**, as before.

**Please read: when the tick reaches the note.**
- The widget does not write into your notes. It only leaves a short line in a small file that the widget and PARAGON share. PARAGON itself writes the tick into the note.
- PARAGON writes it at 3 moments: when it starts, when it comes to the front, and every 10 seconds while it is open.
- So on the Mac, with PARAGON open, the tick is in the note within about 10 seconds.
- On the iPhone, with PARAGON closed, the tick waits until you next open PARAGON. Until then the widget shows the task as ticked, but the note, Apple Reminders and your other device still have it open.
- When the tick is written, the line leaves the widget, and PARAGON says "Ticked on the widget: Book the hotel", or "3 tasks ticked on the widget."
- Why it is built this way: only the app can safely reach the notes folder. A second program writing a note while you type in it, or while iCloud is syncing it, is how a line gets lost.
- The tick is written the same way as a tick in the app. What you are typing is saved first. A repeating task gets its next copy. Reminders follows at the next sync.
- A tick only ever lands on the task you pressed. If that task is gone, already done, or cannot be told apart from another task with the same words and date, the tick is dropped and nothing else is ticked. The task then shows as open again on the widget.
- If the note is still coming from iCloud, or iCloud holds a newer copy of it, the tick waits and is tried again later.
- "Ticked on the widget: …" is only said when the task is really ticked in its note.
- After an update from build 316 or older, the widget shows no tick circles until you have opened PARAGON once.

**4. A new Lock Screen widget: Due today.**
- Before: PARAGON had no widget for the Lock Screen.
- Now: the Lock Screen's widget list has **Due today**, on the iPhone and the iPad. It comes in 3 shapes.
- Round: the number of open tasks due today or earlier, with the word "due" under it. At zero it shows a drawn tick.
- Wide: 1 line in words, for example "3 due today", and under it your next 2 actions. These are the first 2 lines of **Today's actions**.
- The line above the clock: words only, for example "3 due today".
- The words are: "3 due today", "3 due today, 1 overdue", "2 overdue", or "Nothing due today".
- The wide shape with no actions says "Nothing due, nothing waiting".
- If PARAGON has written nothing for today yet (for example, it was not open since yesterday), the widget says "Open PARAGON". It never shows yesterday's number. The round shape then shows the sun mark and no number.
- A task you ticked on a widget is already left out of the number and the lines.
- A tap opens PARAGON on **Today**.
- To add it: hold the Lock Screen, press **Customise**, choose the Lock Screen, press the widget area, and pick PARAGON.

**5. The Today's plan widget is now on the iPhone and the iPad.**
- Before: **Today's plan** was a widget for the Mac only. The iPhone had 3 Home Screen widgets.
- Now: the iPhone and the iPad have it too, in the small, medium and large size. That makes 4 Home Screen widgets on the iPhone, and **Due today** for the Lock Screen. The Mac has 4, as before.
- It shows the same as on the Mac: the plan block that is on now or comes next ("in 25 min", "until 10:15"), and the block after it. The medium size has a ruler of the next 3 hours, the large one of the next 6 hours, with **Calendar** on the left, **Time blocks** on the right, and the line for now.
- A tap opens **Plan** on today. On a day with no blocks it says **No blocks planned today** and **Tap to plan the day**.
- If your iPhone shows widgets tinted or clear, the block's name and the plan blocks take the tint, and the calendar's outlines stay plain. So you can still tell the 2 lanes apart.
- The widget never asks for Calendar access. The **Calendar** lane shows events only when PARAGON on the iPhone already has Calendar access and shows events.

### The focus timer

**6. The focus timer on the Lock Screen and in the Dynamic Island.**
- Before: on the iPhone the running timer showed only inside PARAGON, as the dark bar above the tabs.
- Now: when you start a focus timer on the iPhone or the iPad, it also shows on the Lock Screen and in the Dynamic Island. Nothing changes on the Mac.
- On the Lock Screen: an orange dot, the task's name, the running clock in large numbers, "of 45 min" when a time was planned, and a thin orange bar that fills up to the planned time. There are 2 round buttons: **Pause** (orange) and **Stop**.
- Paused: the dot goes pale, the clock stands still, the words say "paused", and the button becomes **Go on**.
- In the Dynamic Island, closed: the timer mark in orange on the left (the pause mark while paused), and the clock on the right.
- In the Dynamic Island, held open: the name, the clock, the bar, and the buttons **Pause** or **Go on**, and **Stop**, with their words.
- When another app shares the island, PARAGON shows a small ring that fills up to the planned time.
- **Pause** and **Go on** work without opening PARAGON.
- **Stop** stops the clock at once and opens PARAGON on the usual question: **Done, tick it off**, **Not done yet** or **Don’t save the time**. Until you answer, the Lock Screen says "stopped" and "Open PARAGON to save the time", and shows no buttons.
- When the timer is over, the timer leaves the Lock Screen and the island at once. That is: you stopped it and answered, or a new timer replaced it, or the vault was closed.
- A tap on the timer on the Lock Screen or on the island opens PARAGON.
- The timer does not end by itself at the planned time. The bar is then full, the usual notification comes, and the clock counts on, as in the app.
- If you swipe the timer away from the Lock Screen, it comes back the next time PARAGON comes to the front while the timer runs.
- **Start Focus** from Siri or Shortcuts also puts the timer on the Lock Screen and in the island at once.
- The first time, the iPhone itself asks on the Lock Screen "Allow Live Activities from PARAGON?" Press **Allow**. Later it asks 1 more time; press **Always Allow**. These are Apple's questions, not PARAGON's. Apple's name for this kind of Lock Screen display is "Live Activity".
- If you turn Live Activities off for PARAGON in the iPhone's Settings, nothing shows on the Lock Screen and PARAGON asks nothing. The bar in the app is unchanged.

### Safety

**7. Add to Inbox never says "Added" when nothing was saved.**
- The rule: if the **Inbox** cannot be written and the words cannot be kept for later either, the action does not say "Added". It says: "PARAGON could not save this, so it was not added. Nothing was lost from your notes. Please try again."
- This can only happen when both places fail at the same moment, for example when the device has no room left. Your notes are not touched by it.

### Not yet tried on a real iPhone

These things cannot be shown by a test on the Mac or by a simulated iPhone. Please try them on your iPhone and tell me what you see.

- **Siri.** Say each of the 6 first phrases. Does Siri understand them, and does it answer as written above?
- **The Shortcuts app.** Are the 6 actions there under PARAGON, with purple tiles?
- **The system search.** Swipe down on the Home Screen and type a note's name. Is the note there, with its coloured tile? Does a press open it? On the Mac: the same with ⌘Space.
- **The tick on the widget.** On a real Home Screen (and on the Mac's desktop): does the circle tick the line, and is the task ticked in its note after you open PARAGON?
- **The Lock Screen widget Due today**, in its 3 shapes, and **Today's plan** on the iPhone's Home Screen. A test run writes no widget file, so these were never seen on a screen.
- **Tinted and clear widgets** on the iPhone.
- **The Dynamic Island held open**, the bar with a planned time, and the small ring when another app shares the island. Seen on the simulated iPhone were: the closed island, the Lock Screen with **Pause** and **Stop**, **Pause** turning into **Go on**, and **Stop** opening PARAGON on the question.
- **Pause, Go on and Stop on the Lock Screen when the iPhone has closed PARAGON completely.**
- **Apple's question "Allow Live Activities from PARAGON?"** on the Lock Screen.

**After the designer's look.** A strict designer looked at the new screens on the iPhone and fixed these before the upload:
- The focus timer's bar inside the app: **Pause**, **Go on** and **Stop** are now drawn marks. Before, they showed as 2 small dots.
- **Today's actions**, medium size: with 3 or more tasks the heading and the foot were cut off. Now 1 or 2 tasks keep their second row, and 3 or 4 tasks have one row each. "and N more" stands at the end of the foot line.
- The widget's tick circle sits on the middle of its line (it was 3 points too high). The heading of the medium and large size has Today's sun, not a circle that looked like one more tick.
- Lock Screen widget **Due today**, wide shape: the heading was cut ("3 due today, 1 ove…"). With both numbers it now says "3 due, 1 overdue", and both task lines show whole.
- Focus timer on the Lock Screen: "of 45 min" no longer jumps sideways on **Pause**.
- No shortcut could be run on the test phone, so the **Due Today** answer card has not been seen by anyone yet. Please press **Due Today** once and tell me how it looks.

## Build 316 · 13 November 2026

**Dates in plain words, a deadline for a task, more ways to repeat, safer outside copies, and a polish sweep.** This is round 9 of the premium review. Round 8 was build 315. This round has 37 things, on the iPhone, the iPad and the Mac. Three are bigger: you can write "tomorrow 14:00" when you capture, a task can have a **Deadline** besides its date, and **Repeat** has three new choices. Nine make the outside copy and other tools safer or easier. Twenty-five are small fixes to how screens look and read. No button was moved and no screen was put in another order.

**Before (build 315).**
- A date in a capture was only read as `>2026-11-14`, or set with **Today**, **Tomorrow** and **Date…**. The word "tomorrow" stayed plain text.
- A task had 1 date: the day you plan to do it. Only a project had a deadline.
- **Repeat** had 6 choices, always counted from the task's date.
- All outside copies of all vaults went into the one folder **PARAGON Backups**, and 2 vaults there could clear out each other's older copies.
- After a restore from the outside copy, the only sign was a short message that went away after a few seconds.
- A small widget could open 1 place only, and the Mac's capture key was 1 of 3 fixed keys.
- By day, orange warning words, the white words on the coloured band and the cards on the iPhone were hard to read or to see.

**Please read: the new repeats need build 316 on both devices.** Use **On weekdays…**, **Last day of the month** and **Count from the day I finish it** only when the iPhone and the Mac both have build 316. Build 315 does not know these 3 repeats. If a device on build 315 changes such a task (ticks it or moves it), it writes the task again without the repeat, and the repeat is lost. The 6 old choices are safe on every build.

### Task dates

**1. Write the date in plain words when you capture.**
- Before: a date was only read as `>2026-11-14` or `>2026-11-14T14:00`, or set with the buttons **Today**, **Tomorrow** and **Date…**. Words such as "tomorrow" stayed in the title.
- Now: write the date in English words and PARAGON reads it. Examples: "Call the bank tomorrow 14:00", "Send the report next Friday", "Water the plants in 3 days", "Buy presents 13 Dec 9:00".
- What PARAGON read shows as a dashed chip before you save: **Due tomorrow 14:00**, or **Due Friday 2026-11-20**. The date chip now shows the time too; before, it showed the day only.
- The chip has a small **x**. One press takes the date away, and the words stay as normal text. This is for a title like "Watch Tomorrow". If you then write other date words, they are read again.
- Where it works: **Quick capture** (also the Mac's panel from any app, and **Inbox** in the **New** screen), the field **Capture something…** at the top of the **Inbox**, and **Add a task…** at the foot of a note. In the last two, the chip shows under the field while date words are in it.
- The file gets the normal date. "Call the bank tomorrow 14:00", written on 2026-11-13, is saved as `- [ ] Call the bank >2026-11-14T14:00`. The date words leave the title.
- Words that are read: today, tomorrow, day after tomorrow; a weekday (on Friday, by Friday, next Friday); in 3 days, in two weeks, in a month, in 2 years; next week, next month; 13 Dec, December 13th, 13 December 2026; and 2026-12-13 without the `>`.
- A time may follow the date: 14:00, 14.00, 9:30 am, 2pm, noon, at 14.
- "Friday" is the next Friday after today, never today itself. "next Friday" is the Friday of the week after this one. Weeks start on Monday. "next week" is its Monday; "next month" is its first day.
- PARAGON never guesses. These are not read: a weekday in the middle of a sentence ("Prepare Friday meeting"), a short weekday alone ("Enjoy the sun"), a time without a day ("Call at 14:00"), words inside quotation marks, a link or `code`, "tomorrow's", a day that does not exist (31 Feb), and number dates such as 13/12.
- A line that already has a `>` date keeps that date; no words are read. Only the first date in a line is read.
- With **A note** chosen in **Quick capture**, nothing is read: only a task has a date.
- If you use **Date…** while words are read, the date you pick replaces them.
- English words only. Not read: the **+** in **Start the day**, the share sheet, a capture by link, and lines you type directly into a note's text. There is no chip there to check it.
- The **ⓘ** lists in **Quick capture** and beside **Add a task…** name the new words.

**2. A task can have a Deadline besides its date.**
- Before: a task had 1 date, the day you plan to do it. Only a project had a deadline.
- Now: a task can also have a **Deadline**: the day it must be finished by.
- On the task's row you see a small red mark of its own (a pennant on a finish line, not the project's flag) and words: "7 days left", "1 day left", "Due today", "1 day late", "3 days late". The words are grey while there is time. They turn red on the day itself and after it. A finished task shows a grey flag and the date.
- To set it: right-click the task (hold it on the iPhone) › **Deadline** › **Pick a date…** or **In a week**. **Remove deadline** takes it off.
- Or open the task's date window. It now has 3 pages, chosen at the top with Apple's own control: **Date**, **Deadline** and **Repeat**. The window keeps one height on all three pages. On **Deadline**, pick the day and press **Save**. **Remove deadline** clears it. **Cancel** (Escape on the Mac) changes nothing. A deadline is a day only; it has no time of day.
- Moving the task to another day never moves the deadline. This holds for **Reschedule**, the swipe to **Tomorrow** and dragging.
- A task with a deadline no longer shows its date in red when that day has passed. For such a task, late means past the deadline, and the flag shows the red.
- The flag shows on task rows, on lines in the **Inbox**, and on the Inbox's chosen line.
- When you tick a repeating task with a deadline, the next one keeps the same number of days between its date and its deadline. Do on Tuesday, finished by Friday, stays so. A repeating task with only a deadline gets the next deadline.
- In the file it is `@deadline(2026-11-20)` on the task's line.
- The deadline is not sent to Apple Reminders. The reminder's date is still the task's date, as before. Setting or clearing a deadline starts no sync, and a change in Reminders never removes it.
- Not changed: **Overdue** on **Today**, the **Weekly review** and the widgets still go by the task's date, not by the deadline.
- On build 315 and older, the deadline is not lost, but it shows as the text "@deadline(2026-11-20)" in the task's title. Build 316 reads it again.

**3. Repeat: chosen weekdays, the last day of the month, and counting from the day you finish.**
- Before: **Repeat** had 6 choices (every day, week, 2 weeks, month, 3 months, year), always counted from the task's date.
- Now: under the 6 choices, the **Repeat** menu also has **On weekdays…**, **Last day of the month** and **Other…**. When the task repeats every so many days, weeks, months or years, there is also **Count from the day I finish it**, with a tick when it is on.
- **On weekdays…** and **Other…** open the task's date window on its new **Repeat** page. It has 4 choices: **Does not repeat**, **Every…**, **On weekdays** and **Last day of the month**.
- **Every…** is one line: the word "Every", a number from 1 to 999 with **−** and **+**, and a menu with day, week, month or year, for example every 10 days. Under it is the switch **Count from the day I finish it**.
- **On weekdays**: 7 equal buttons in one row, **Mon** to **Sun**, and the button **Monday to Friday**.
- One grey sentence says what your choice does. The buttons are **Cancel** and **Save**. On the Mac, Escape is **Cancel** and Return is **Save**. Nothing is written before **Save**.
- The task's row says the rule in words: "Every Mon, Wed, Fri", "Every working day", "Last day of the month", "10 days after it is done".
- **Count from the day I finish it**, an example: water the plants every 10 days. It was planned for the 1st, and you did it on the 13th. The next one is on the 23rd. Counted from its date it would be the 21st.
- **Last day of the month** knows short months: 28 or 29 February, 30 April.
- Ticking the task in Apple Reminders makes the next one by the same rules.
- The 6 old choices work as before.
- Use the 3 new repeats only when both devices have build 316. See **Please read** at the top of this entry.

### Backups

**4. Each vault has its own folder for outside copies.**
- Before: every outside copy went straight into the folder **PARAGON Backups**. Two vaults that used the same folder cleared out each other's older copies.
- Now: each vault has its own folder inside **PARAGON Backups**. Its name is the vault's name and the vault's identity (36 letters and numbers), for example "Notes 6F1C…". New copies go there.
- Clearing out old copies only touches copies that are surely this vault's own. A copy with no mark, and a copy of another vault, is never cleared out.
- Copies made by earlier builds stay where they are. They are still listed under **Restore from the outside copy…** and can still be restored. Nothing is moved.
- A device still on build 315 does not see the new folders, so it cannot clear them out.

**5. Two identities of one vault become one: the older one.**
- Before: the vault got its identity with the first outside copy. If the iPhone and the Mac each made that first copy before iCloud had brought the identity across, there were 2 identities. Copies marked with the one that lost looked like another vault's, and were not offered for a restore.
- Now: every identity is noted in a small file of its own, with the day it was made. Both devices see both and both keep the older one. The other one stays known as an older name of the same vault. Its copies are still offered for a restore.
- Limit: an identity that was already lost before build 316 cannot be found again. Copies marked with it stay on disk, untouched, but are not offered.

**6. The result of a restore stays in Settings.**
- Before: after **Restore from the outside copy…**, the only sign was a short message at the bottom of the window, like "Restored 23 files from the outside copy of …". It went away after a few seconds, and it counted files, not notes.
- Now: in **Settings › Second copy, outside the vault**, under the button **Restore from the outside copy…**, one line stays, for example **Restored 15 notes from 2026-11-13 08:57**. The day and time are the copy's.
- The line is still there after you close **Settings** and after you quit PARAGON, until the next restore. It is kept on each device by itself.
- With pictures or other files too, it says, for example, "Restored 15 notes and 4 other files from 2026-11-13 08:57". If some files could not be written, it says how many.
- The short message in the main window uses the same words.

**7. "Restoring…" where it said "Syncing…".**
- Before: during a restore from the outside copy, the sync line and the sync ring said "Syncing…", because a restore holds the sync.
- Now: they say **Restoring…**. This is on the ring on the iPhone, the line at the foot of the sidebar on the Mac and the iPad, the Mac menu bar item, and the button in **Settings › Reminders sync**. Under **Restore from the outside copy…** it also says **Restoring…** while it runs.

### The weekly review

**8. Today says "No weekly review yet".**
- Before: **Today** showed "Last weekly review: N days ago" only after you had pressed **Review done** at least once. If you never did, you saw nothing.
- Now: when PARAGON has been used on this device for 7 days or more, and **Review done** was never pressed, **Today** shows **No weekly review yet**, in the same place and look. A press opens the **Weekly review**.
- After the first **Review done** it is gone for good, and the old line takes over.
- PARAGON did not store your first day before build 316. At the first start of build 316 it notes today, or the day of the oldest backup inside the vault when that is earlier. So the line can show at once.
- It is not shown while notes are still coming from iCloud.

**9. Weekly review on the iPhone: closer steps, ticks in one line.**
- Before: the folded steps were about 66 points apart. The tick of a finished step came straight after the words, so it sat in a different place on each line.
- Now: the steps sit closer. The tick of every finished step sits at the right end of its line, one under the other. The tick's new place is the same on the iPad and the Mac.

**10. Weekly review on the Mac: headings are not cut.**
- Before: beside an open note, a heading was cut, like "2. Reschedule or drop o…".
- Now: a heading takes up to 2 lines.

### Capture, focus and find

**11. Mac: Record my own key… for quick capture from any app.**
- Before: **Settings › Quick capture › Key from any app** had **Off** and 3 fixed keys. The first, ⌃⌥Space, can already be the macOS key for the next input source.
- Now: under the list is the button **Record my own key…**. A small window opens. Press your keys, and they show as symbols, for example ⌥⌘K. The buttons are **Cancel** and **Save**; Escape is **Cancel**, Return is **Save**.
- A key needs ⌘ or ⌃. A key by itself, or with only ⌥ or ⌥⇧, is refused, and a line says why: it would stop you typing that key or sign (for example @ on a Swedish keyboard) in every app.
- A key that nearly every app already uses (⌘C, ⌘V, ⌘Z, ⌘Q, ⌘Tab, ⌘Space and others) is refused too, so copy and paste keep working everywhere. Other keys that macOS uses get a warning, and you may still save them.
- After **Save** the list shows **My own key: ⌥⌘K**, and the key works at once. If macOS does not give the key, the old line shows: "Another app already uses this key. Pick a different one."
- **Save** is always full colour. Pressed with nothing recorded, it says "Press the keys first."
- macOS asks for no permission. The key is kept on each Mac by itself.

**12. Focus on this, without the long-press menu.**
- Before: since build 312, on most lists **Focus on this** was only in the right-click menu (hold on the iPhone).
- Now, on the iPhone and the iPad: swipe a task from the right. Beside **Tomorrow** there is a second button, **Focus**. **Tomorrow** stays first, and a full swipe still means **Tomorrow**.
- Now, on the Mac: with the pointer over a task's row, a small timer button shows at the right end of the row. A press starts the clock. The swipe works with the trackpad too.
- The menu keeps **Focus on this** as its first item. Lines in the **Inbox** are unchanged. As before, there is no **Focus** on a finished task or on a task in a Work note.

**13. Find in note on the iPad.**
- Before: on the iPad, with its 3 columns, there was no **Find in note**. It was only in the iPhone's **…** menu and on the Mac's ⌘F.
- Now: the iPad's toolbar over an open note has a **Find in note** button, a magnifying glass, right after the pencil. It opens the same find bar as on the iPhone.

**14. Find in note on the iPhone: the title no longer lies on the text.**
- Before: with the find bar up, the note scrolled under a see-through top bar, so the note's title lay on top of the text.
- Now: while the find bar is up, the top bar is solid. The text scrolls under it, unseen.

### Widgets

**15. A new small widget: One list.**
- Before: a small widget can open 1 place only. The small **What is waiting** opens the first list with something in it; the small **Today's actions** opens **Today**.
- Now: a new small widget, **One list**. It shows the list's name and mark, one big number, and a few words, like "3 due today" or "Nothing overdue". A press opens that list.
- Choose the list with the widget's own **Edit Widget**: **Today**, **Overdue**, **Inbox** or **Review**. It starts as **Today**. You can place one widget for each list. On the iPhone and on the Mac.
- A zero is grey, as on **What is waiting**. The words at zero are "Nothing due today", "Nothing overdue", "The Inbox is empty" and "Nothing for a look".
- The widgets you already placed are not changed.

### Settings and help

**16. What's new: the date in a heading is written 2026-11-13.**
- Before: the headings of **What's new** said "Build 315 · 13 November 2026".
- Now: they say "Build 315 · 2026-11-13", like every other date in PARAGON. On the iPhone, the iPad and the Mac. The search field of the page now finds "2026-11" in a heading, not "November".

**17. What's new on the iPhone: no empty band above the search field.**
- Before: opened from **Settings**, the page had an empty band of about 100 points above **Search this page**.
- Now: the band is gone. The bar has a small title ("What's new", "How it works", "Words"), and the search field sits right under it. The same on the iPad.

**18. iPhone Settings: "If both changed" fits on one line.**
- Before: on the iPhone, the row **When both sides changed** put its value on a second line.
- Now: on the iPhone the row is **If both changed**, with the values **Note wins** and **Reminder wins**, on 1 line. The Mac and the iPad keep **When both sides changed** with **The note wins** and **The reminder wins**. The setting itself is the same.

**19. Settings › About: the technical lines are behind Details.**
- Before: **About** showed **Version**, then **Device id** (the id broke onto a second line) and a sentence about how the sync keeps its links.
- Now: **About** shows **Version** and a row **Details**, closed at first. Open **Details** to see **Device id**, with the id under it on 1 line, and the same sentence. You can copy the id. Nothing was removed.

**20. Settings › Vault: the folder in plain words.**
- Before: **Folder** showed the raw path, like "/Users/…/Library/Mobile Documents/com~apple~CloudDocs/…".
- Now: **Folder** shows the folder's name and where it is, for example "PARAGON Vault · in iCloud Drive". The place is "in iCloud Drive", "in Dropbox", or "on this Mac" (on the iPhone "on this iPhone", on the iPad "on this iPad").
- On the Mac there is a new button **Show in Finder** under **Choose folder…**. The full path shows when the pointer rests on the row.

**21. Mac menus: no dots where no window opens.**
- Before: **File › Search Everywhere…** and **Go › Plan…** had three dots, but neither opens a question.
- Now: they are **Search Everywhere** and **Plan**. **New…** and **Quick Capture…** keep their dots.
- Two hover tips on the Mac no longer repeat the words of their own empty box: the week's goal box and the **How was the week?** box.

**22. Mac: the tip on the sync ring says what a press does.**
- Before: the tip of the ring at the foot of the sidebar said "Sync tasks with Apple Reminders now (⇧⌘R).", but since build 312 a press opens a small menu.
- Now: "The sync with Apple Reminders. Press for Sync now and the other choices; ⇧⌘R syncs at once."

### Colours by day

**23. Orange warning words are darker by day.**
- Before: warnings were written in Apple's orange, #FF9500. On white that is 2.2 to 1, too pale to read well. This was on iCloud notices, "Missed", "Calendar access is off", "too much for today", the priority marks and others.
- Now: #B35300 by day. That is 5.1 to 1 on white and 4.6 to 1 on the page. At night it is #FFA23A, as bright as before. About 50 places. Only the colour changed, no words. Small words in an orange capsule are #9F4B08.

**24. The coloured band by day runs to a darker end.**
- Before: by day the band faded from the part's colour to a lighter end. White words at the far end measured 2.9 to 3.5 to 1. The small words on the band were white at 85 %.
- Now: the band runs to an end that is 18 % deeper, for example **Today** #6B4EA8 to #58408A, **Inbox** #5E7D12 to #4D660F, **Projects** #2E7D5B to #26664B. Three starts were made a little deeper so white reads 4.5 to 1: **Plan** #C05E0C is now #B6590B, the blue of the line for now #4B7F9E is now #477996, the morning orange #D4640A is now #B65609. The other 10 are unchanged.
- White words now measure 4.7 to 8.0 to 1 at the start and 6.4 to 10.1 to 1 at the end. The small words on a band are full white. The night band is unchanged.

**25. iPhone cards can be seen by day.**
- Before: a card was white with 7 % of its part's colour. In **Settings** and **Today** that was #F5F3F9 on the page #F3F5F8: 1.01 to 1, nearly invisible.
- Now: 12 % by day on the iPhone. **Settings** and **Today** #EDEAF5 (1.09 to 1 against the page), **Inbox** #ECEFE3, **Projects** #E6EFEB, **Areas** #F8E8EF, **Resources** #E6EEF6, **Goals** #F2EEE2. Soft grey words on the new card read 5.0 to 1.
- Unchanged: night (13 %), the Mac and the iPad (7 %), and the page colour.

**26. iPhone at night: "Add a task…" is no longer a black box.**
- Before: the field **Add a task…** at the foot of a note was a pure black box at night. So were **Search for a word** on the Search page and **Capture something…** at the top of the **Inbox**.
- Now: all 3 are the app's own field on the iPhone: #FFFFFF by day and #1E2228 at night, with a thin line of 1 point around it (#E2E6EB by day, #2E333A at night) and round corners of 8 points. The Mac and the iPad are unchanged.

### Lists and screens

**27. Inbox: Add is always full colour.**
- Before: **Add** beside **Capture something…** was pale while the field was empty.
- Now: **Add** is always full colour, on the iPhone, the iPad and the Mac. Pressed with an empty field, it puts the cursor in the field and adds nothing.

**28. iPhone sheets: Save is a filled button.**
- Before: on the edit sheets with **Cancel** at the left (new project, goal, area, **Start the day**, **Close the day** and others), the word at the right was a coloured word that went grey when it could not act.
- Now: it is a filled button in the part's colour, as on the capture sheet. When it cannot act, it is a pale fill with the word in the part's colour. Its place is the same. iPhone and iPad.

**29. Daily note on the iPhone: the date is no longer there 3 times.**
- Before: the date was in the top bar, again in the band right under it, and a third time as the first line of the note's own text.
- Now: the top bar of a daily note is empty on the iPhone. The back arrow and the **…** menu stay. The band says the date. Your text is not touched. On the Mac and the iPad the title stays.

**30. iPhone: bands no longer repeat the line under them.**
- **Inbox**. Before: the band said "1 waiting" and the line under it "1 to sort". Now: the line "… to sort" is not shown on the iPhone. The Mac and the iPad keep it.
- **Plan**. Before: the band said "No time blocks today" and the line under the day's name "No blocks yet". Now: when the day shown is today, that line no longer counts the blocks. It still counts events, like "2 events". On another day the line is as before.

**31. Plan: the count is right at once, the message is above the tab bar.**
- Before: right after you added a block, the **Plan** band on the iPhone still said "No time blocks today". The message "Added to your plan at 22:15." lay on top of the tab bar. **Not planned yet** in **Plan the week** listed an action that already had a block.
- Now: the band counts the blocks of today's plan, so it says "1 time block today" at once. Messages at the foot of the iPhone sit 66 points up, above the tab bar (16 before). **Not planned yet** leaves out an action that has a block on any day of the week shown.

**32. iPhone: a note stays on the tab you opened it on.**
- Before: with a note open on one tab, a change to another tab could show the same note there. **Today** showed a note you had opened in **Browse**.
- Now: a note stays on its tab. When you come back to that tab, the note is still open there.

**33. Texts that were cut.**
- **Projects** list, second line ("Next: Define the outcome and the first step"): up to 2 lines (1 before).
- **Not planned yet** tiles in **Plan the week** and **Start the day**: the action's words are cut last; the note's name gives way first.
- Snippets list: the preview takes 3 lines (2 before).
- **Calendar**, the day heading ("Thursday 2026-11-12"): 1 line, shrinking to 75 % in a narrow column. Before, it broke into 2 lines.

**34. Map: cleaner lines, longer titles.**
- Before: a line ran from every action row up to its box, through the rows above. A long box title was cut after 1 line. The iPhone's top bar had an empty slot between **Arrange** and **Export**. On the Mac a small map sat in the middle of its page, with an empty band of about 90 points above it.
- Now: the actions under a box share 1 line, to the first of them. A box title takes 2 lines. The empty slot is gone. A small map starts at the top of the page.

**35. Mac Projects: a group heading of one line is lower again.**
- Before (since build 310): every group heading had 8 points above and below.
- Now: a heading of 1 line has 4 points above and below. Only a name on 2 lines gets the 8 points.

**36. Mac Search: no empty band, and a row in the sidebar.**
- Before: on a wide window the tick boxes sat in the middle of a taller area, with an empty band above them. The sidebar showed no chosen row while Search was open.
- Now: the boxes start right under the line that says what is looked for. While Search is open, the sidebar shows a **Search** row under **Look back**, as the chosen row. It goes away when you choose another row.

**37. Small things.**
- **New** sheet, the 6 tiles: 5 points of room left and right of the word (2 before), so "Aspiration" and "Resource" do not touch the tile's edge.
- Fold arrows are bigger: 16 points beside the group headings of **Projects** (12 before), and 14 points beside the rows of **Aspirations** and the status headings of the **Goals** list (12 before).

### After the designer's look

A strict designer looked at every new screen of this build on the iPhone and listed 15 points. All 15 are in this build.

**38. A task row with a deadline and a repeat stays tidy.**
- Before (first try of this build): the small line under the title broke into three lines, and a project's name was cut inside a word. The row was 108 points tall.
- Now: every fact (date, deadline, repeat, project) stays whole. When the row is full, whole facts move to a second small line. Only the project's name may shorten, with "…". The row is about 88 points with two small lines, 68 with one.

**39. Inbox: the keyboard can be put away.**
- Return on the empty field closes the keyboard, as in build 315. Dragging the list closes it. Pressing a line closes it.
- **Add** with nothing typed puts the cursor in the field. After **Add** with words the cursor stays in the field, as in build 315.

**40. The task's date window: one height, one colour, one word.**
- The window is 730 points tall on all three pages, so **Date · Deadline · Repeat** no longer move under your finger.
- The whole window has one colour: the colour of the note the task lives in (from the Inbox: green).
- The button says **Save** on all three pages. Other date windows (a goal's target, a project's deadline) still say **Set**.
- Choices in the window are 32 points tall.

**41. Main buttons are never pale.**
- **Save** on the **New** sheet (Project, Goal, Area, Resource, Aspiration) keeps its full colour while the name is empty. Pressed with no name it saves nothing, puts the cursor in **Name** and says "Give it a name first."
- The round send arrow beside **Add a task…** keeps its full colour. Pressed with nothing typed it puts the cursor in the field.
- **Set** or **Save** in a date window keeps its full colour. With a date that cannot be read it does nothing, and the red line "Write the date as 2031-12-01." says why.

**42. The date chip under a field.**
- It starts where the field starts, and it has the screen's colour (green in the Inbox). It is 28 points tall, and its **x** has a 28 by 28 point touch area.

**43. The task menu has a mark on every line.**
- Before: only **Focus on this** had a mark. Now: every line has its hand-drawn mark. **Remove date** and **Remove deadline** are red.

**44. Calendar › Day on the iPhone: the daily note opens.**
- Before: **Create the daily note** made the note but did not open it, and **Open the daily note** did nothing. This was also so in build 315.
- Now: both open the note.

**45. Smaller things.**
- What's new, How it works and Words in PARAGON on the iPhone and iPad: the page's name stood twice. Now it stands once, in the bar.
- **Projects**: when a project's small line needs two lines, the lower one starts under the upper one, without a dot.
- **Settings › About › Details**: what is inside starts where "Version" starts.
- **Settings › Second copy**: the restore result has a green tick and small grey print, and "from 2026-11-13 16:53" stays together.
- **Weekly review**: a step's heading shows its count or its tick, never both.
- **Settings › Widget**: the grey text is no longer drawn over the row above.

### Looked at and left as it was

- **Weekly review reminder**: your own day and time were already there (**On** and **At**, since build 315). Nothing to build.
- "Add a task…" staying in the middle of the page after Search: it could not be made to happen, so nothing was changed.
- **Cancel** in the icon picker (a grey outline) comes from the icon library all AMS apps share. It is left for a change there.
- The **Map** on the iPhone is wider than the screen and scrolls sideways, so a box can be cut at the right edge. A fix needs a new starting zoom, which is your choice.
- The tick of the find bar on the iPhone stays Apple's blue. It cannot be coloured.

## Build 315 · 13 November 2026

**Small features, in many places.** This is round 8 of the premium review. Round 7 was build 314, the Mac window. This round adds 17 small things, on the iPhone, the iPad and the Mac: a third answer when the sync asks about a list, a way to put the outside copy back, a button and a reminder for the weekly review, a time of day in **Quick capture**, find and share in a note, widgets that open the right place, a way forward on every empty screen, and the version in **Settings**.

**Before (build 314).**
- When the sync asked about a Reminders list with the same name as a note, the only answers were **Do it** and **Cancel**. To keep the two apart you had to rename the note or the list.
- The second copy outside the vault could only be put back by hand, in Finder.
- PARAGON did not know when you last did the weekly review, and had no reminder for it.
- The **Date…** button in **Quick capture** gave a date only, and a second press added a second date to the line.
- A press on a widget only opened PARAGON, wherever it was.
- You could not search inside one note, and you could not share a note.
- An empty list was an icon and one title.
- The list of versions was called "Version history", and **Settings › Help** on the Mac had 1 row.
- The version was at the foot of the Mac sidebar and at the foot of **Browse** only.

### Reminders sync

**1. A third answer when the sync asks: Keep them apart.**
- Before: when a Reminders list has the same name as a note, and holds reminders PARAGON did not make, the sync stops and asks (**Sync stopped to ask you**). There were 2 buttons, **Do it** and **Cancel**. The last sentence said "To keep them apart, cancel and rename the note or the list."
- Now: there are 3 buttons: **Keep them apart**, **Do it** and **Cancel**.
- **Keep them apart** is for when the note and the list are two different things. One press: PARAGON remembers that list and does not ask about it again. The list and the note stay as they are. Nothing is copied either way, and the note's text is not touched.
- The last sentence of the question now says: "If the note and the list are two different things, choose Keep them apart: PARAGON leaves both as they are and does not ask about this list again."
- A short message says, for example, "The list “Trip” is kept apart". Then the sync runs again by itself.
- If the same sync also wanted to cancel or delete many things, it asks about that again, by itself, after **Keep them apart**.
- What this costs: while a list is kept apart, the tasks of the note with that name do not go to Reminders. The note has no list of its own there.
- The choice is kept in the vault. So the iPhone and the Mac both know it, and it is still there after you close the app.
- A list that is already joined to its note stays joined. **Keep them apart** never cuts a link that is already there.

**2. Settings: Lists kept apart, with Connect again.**
- Before: there was no such list.
- Now: **Settings** has a group **Lists kept apart**, just under **Reminders sync**. It shows the name of each list you keep apart, with a **Connect again** button beside it.
- **Connect again** forgets the choice. Nothing is joined by that press. The next sync asks you about the list once more.
- When you delete a list you kept apart, the device you made the choice on forgets it at the next sync. A new list with the same name is asked about like any other.
- With no list kept apart, the group is not shown.

### Backups

**3. Restore from the outside copy.**
- Before: the second copy outside the vault (build 308) could only be put back by hand, in Finder.
- Now: **Settings › Second copy, outside the vault** has a new button, **Restore from the outside copy…**.
- It first asks. The question names the vault and the outside copy: when it was made, like 2026-11-13 14:05, where it is kept, and how many notes it holds. The buttons are **Cancel** and a full-colour **Restore**. On the Mac, Escape is **Cancel**.
- With more than 1 outside copy, the question lists them, newest first, as the backups inside the vault are listed: the date, the number of notes, and "made just before a restore" for a copy a restore saved. The newest is chosen to begin with. Press another row to choose it.
- Only copies of this vault are offered. Each new outside copy says which vault it is of; a copy of another vault in the same folder is not shown. A copy made before build 315 does not say it. It is shown with the words "made before build 315" and the names of its folders, so you can tell.
- **Restore** puts the notes, pictures and sketches of that copy back into the vault, over the versions you have now.
- Before anything is put back, PARAGON saves what you have now, 2 times: as a backup inside the vault (it is listed under **Restore a copy** as "before restore") and as a new outside copy with your pictures. If one of the two cannot be saved, nothing is restored.
- Nothing is deleted. Notes and pictures you made after the copy stay. The copy you restored from stays too.
- A note that is still coming from iCloud is never written over. The app names what it could not put back. While notes are still coming from iCloud, the restore does not start at all, and says why.
- A file of the copy that is not on this device (still in iCloud or Dropbox) is not put back and is named. The note in the vault stays as it was. A file is never taken out before its copy is safely written.
- No sync runs during a restore, and a restore does not start during a sync. It says: "A sync is running, so nothing was restored. Try again when it has finished." The same holds for **Restore a copy**.
- With no outside copy yet, the question says "There is no outside copy yet." and has only **Cancel**.
- Afterwards a short message says, for example, "Restored 212 files from the outside copy of 2026-11-13 14:05".
- To undo a restore: **Restore a copy**, and choose the one marked "before restore".

### The weekly review

**4. Review done.**
- Before: the **Weekly review** ended with step 8, and PARAGON did not know when you last did it.
- Now: under step 8 is one button, **Review done**, filled in the review's colour. Press it when you have walked through the review.
- PARAGON writes today's date into this week's note. So the iPhone and the Mac both know. If this week has no weekly note yet, the press makes it.
- The line beside the button says **Last done Thursday 2026-11-05**, or **No review recorded yet**.
- After a press the button is gone until tomorrow: a tick and **Review done today** stand there, in the review's colour.

**5. Today says when the review is late.**
- Before: nothing told you that a week had passed without a review.
- Now: when the last **Review done** is more than 7 days old, one line under the date on **Today** says, for example, **Last weekly review: 9 days ago**. Tap it (click on the Mac) and the **Weekly review** opens.
- Exactly 7 days is still on time. So a review every Sunday never shows the line.
- The line shows only after your first **Review done**. Before that press, PARAGON has no date to count from, and the line never shows.

**6. A reminder for the weekly review.**
- Before: **Settings** had 2 reminders, **Morning reminder** and **Evening reminder**.
- Now: there is a third, **Weekly review reminder**, with the switch **Remind me to do the weekly review**. Turned on, it shows **On** (the day, Monday to Sunday) and **At** (the time).
- It starts as Sunday at 17:00, and it is off until you turn it on.
- It is one notification a week. Press it and the **Weekly review** opens.
- **Try it now** sends one in 10 seconds, as for the other two.
- The reminder is set on each device by itself, like the other two. Turn it on where you want it.

### Capture and dates

**7. Quick capture: the date window has a time of day, and a new date replaces the old one.**
- Before: the **Date…** button in **Quick capture** opened a window with a date only. A time had to be typed by hand. And a second press on **Date…** added a second date to the line.
- Now: **Date…** opens the same date window a task has, with its **At** line, the four quick times (**09:00**, **12:00**, **14:00**, **16:00**) and **No time of day**.
- Example: "Call the bank" with 2026-11-14 at 14:00 becomes `Call the bank >2026-11-14T14:00`.
- Press **Date…** again and the date already on the line is changed. It is not added a second time.

**8. Close the day: "Day…" has the At line too.**
- Before: **Day…** in **Close the day** moved a task to another day, with no time.
- Now: the same window opens, with the **At** line. It opens on the task's own time. You can give the task a time, change it, or take it away.

**9. Mac: a key for quick capture from any app.**
- Before: ⇧⌘N opened quick capture only while PARAGON was in front. From another app you used the item in the menu bar.
- Now: **Settings › Quick capture** has **Key from any app**, with 4 choices: **Off**, **⌃⌥Space**, **⌃⇧Space** and **⌃⌥⌘Space**.
- The key is **Off** until you choose one. Nothing changes for you before that.
- Press the key in any app and a small capture panel opens in the middle of the screen. The app you were in stays in front.
- Write and press Return: the line is saved and the panel closes by itself. Escape, or the key again, closes it without saving.
- macOS does not ask for any permission.
- If another app already uses the key, **Settings** says "Another app already uses this key. Pick a different one."
- The choice is kept on each Mac by itself. It is not in the vault.

### Inside a note

**10. Find in a note.**
- Before: **Search** looked through all notes. You could not search inside the one note you had open.
- Now, on the Mac: **⌘F**, or **Edit › Find in Note**, shows Apple's find bar above the note's text. **⌘G** goes to the next place and **⇧⌘G** to the one before. The bar shows how many places it found.
- Now, on the iPhone: the note's **…** menu has **Find in note**.
- Find works on the text you edit. So a note in **Read** is switched to **Edit** first, and stays in **Edit**.
- **⇧⌘F** is still **Search Everywhere**.

**11. Share a note.**
- Before: a note could only leave PARAGON as its file, by hand in Finder.
- Now: an open note has **Share…**, with 3 choices. **As PDF** makes A4 pages that look like **Read**, with tasks as boxes. **As plain text** is what you wrote, without the settings block at the top. **The file itself** is the note's own .md file.
- On the Mac and the iPad, **Share…** is a button in the note's toolbar, between **Archive** and **Delete**. On the iPhone it is in the note's **…** menu.
- On the Mac the menu also has **Show in Finder**, which shows where the note's file is.
- What is shared is always a copy. Nothing another app does can change your note.
- What you typed last is saved first, so the copy is never old.

### Getting around

**12. Widgets open the right place.**
- Before: a press on a widget only opened PARAGON, wherever it was.
- Now, on **Today's actions**: each line opens its own note.
- Now, on **What is waiting**: each of the 4 numbers opens its own list. *Due today* and *overdue* open **Today**. *Inbox* opens the **Inbox**. *For a look* opens the **Weekly review**.
- Overdue has no screen of its own, so it opens **Today**. If the **Overdue** part is folded there, it stays folded.
- The small widget size can open one place only (Apple's rule). Small **Today's actions** opens **Today**. Small **What is waiting** opens the first of its 4 lists that has something in it.
- A side effect on the iPhone: a link or a widget that opens **Today** or the **Inbox** now changes to that tab, and the tab goes back to its first screen. Before, the iPhone stayed on the tab you were on.
- **Today's plan** on the Mac still opens **Plan**, as before.

**13. Mac: two more keys in the Go menu.**
- Before: **⌘1** to **⌘5** (**Inbox**, **Today**, **Plan**, **All actions**, **Aspirations**).
- Now: also **⌘6** **Projects** and **⌘7** **Weekly review**. The first 5 are unchanged.

**14. Empty screens show a way forward.**
- Before: an empty list was an icon and one title.
- Now: each has one small button in the part's colour, or one short grey line.
- **Waiting for**: **Make a line wait…** opens **Quick capture** with "Waiting for " already typed. Add "Anna: the quote" and save. The line is then in this list, under Anna.
- **Inbox** (Inbox zero): **Capture something…**
- **All actions** (Nothing open): **Capture an action…**
- **Map** (Nothing to map yet): **New goal…**
- **Aspirations**, with **All of them** on: **New aspiration…**
- **Calendar** with no daily notes: **Open today's note**. A day with no note: **Start this day's note**.
- **Templates**: **New template…**
- Any other empty list of notes: **New…**
- **Deleted**: "A note you delete is kept here for 30 days"
- **Archive**: "A note comes here with Move to Archive"
- **Recent**: "Open any note and it is listed here"
- **Tags**: "Write a word with # in front, like #travel, in a note or a task"
- **Snippets**: "Write one in Templates › Snippets, with a name above each block"
- **Projects**, **Areas**, **Resources**, **Goals** and **Work** already had their **New …** button and keep it.
- Not changed: "Nothing matches" in a search, the "Pick a …" panels on the Mac, and the pages that say notes are still coming from iCloud.

### Help and the version

**15. Mac: Settings › Help has "How it works" and "What's new".**
- Before: **Settings › Help** on the Mac had 1 row, **Words in PARAGON**.
- Now: it has 3 rows: **How it works**, **Words in PARAGON** and **What's new**. Each opens the Help window on that page.
- The **Help** menu in the menu bar is still there, with the same three.

**16. The list of versions is called "What's new" everywhere.**
- Before: it was "Version history" in the iPhone's **Settings**, in the Mac's **Help** menu, and on the switch at the top of the Help window.
- Now: it is **What's new** in all three places, and the page's own heading says **What's new** too. It is this page.

**17. The version, in Settings too.**
- Before: **Settings › About** showed only the **Device id**. The version was at the foot of the Mac sidebar and at the foot of **Browse** on the iPhone.
- Now: **Settings › About** also shows **Version**, like 1.0 (315), as its first row, on the iPhone, the iPad and the Mac.
- The foot of the Mac sidebar and the foot of **Browse** still show it.
- Behind the scenes: a new check fails when the build number in the app and the newest entry of this page are not the same. So the app can never show one number over a list that starts with another.

**What did not change.** Your notes, tasks and backups. How the sync joins a note and its list when you press **Do it**. The Mac window of build 314, the colours of build 310 and the icons of build 311. A project's deadline, a goal's target date and the day something ended are still a date only, with no time of day.

**The version.** It shows as "PARAGON 1.0 (315)".

## Build 314 · 13 November 2026

**The Mac window, tidied.** This is round 7 of the premium review, and it is for the Mac only. The iPhone is unchanged. The iPad is unchanged too, and keeps its **Search** row in the sidebar. Round 6 was build 312 (and 313, the same app sent again). This round is about the Mac window: how the sidebar is arranged, how wide a list is, and where you search.

**Before (build 313).**
- The Mac sidebar had five groups, and **All actions** sat under **Recent** and **Done**, far from **Today**.
- Only the **Tools** group could be folded. Its arrow was the only one.
- **Search** was a row in the sidebar, and also a field in the toolbar.
- A screen that is only a list (**Today**, **All actions**, **Done** and others) was a narrow column of 220 to 280 points, with a big empty "New…" panel beside it.
- Every Mac list had its own small **Search notes** field at the top.
- The only keyboard shortcuts for moving were the ones for **Plan** (⇧⌘P) and the **Map** (⇧⌘M).

### The sidebar

**1. Mac: four groups, each with a name that says what is in it.**
- Before: five groups, and **All actions** far from **Today**.
- Now: **Do** (**Inbox**, **Today**, **Plan**, **All actions**), **Goals and PARA** (**Aspirations**, **Goals**, **Projects**, **Areas**, **Resources**, **Archive**), **Look back** (**Calendar**, **Weekly review**, **Map**, **Recent**, **Done**, **Deleted**) and **Tools** (**Templates**, **Snippets**, **Tags**).
- **All actions** moved from beside **Recent** and **Done** to under **Do**, next to **Today** and **Plan**.
- The long press on the **Goals and PARA** heading still shows **Work**, as before.

**2. Mac: every group heading folds its group away.**
- Before: only **Tools** had a fold arrow.
- Now: every heading has a small arrow. Click the heading to fold the group shut, and again to open it. PARAGON remembers what you folded, also after you close the app.
- **Tools** starts folded, the first time. Open it once and it stays open.
- Nothing is lost by folding: the rows are still there, and **Go** in the menu bar reaches every one of them.

**3. Mac: no Search row in the sidebar.**
- Before: **Search** was a row in the sidebar and a field in the toolbar, two ways to the same place.
- Now: the row is gone. The search field in the toolbar does the job (see 6). **⇧⌘F** still jumps to it.
- The iPad keeps the **Search** row, because it has no search field in its toolbar.

**4. Mac: five new shortcuts in the Go menu.**
- Now: **⌘1** **Inbox**, **⌘2** **Today**, **⌘3** **Plan**, **⌘4** **All actions**, **⌘5** **Aspirations**.
- Before: you needed the mouse, or ⇧⌘P for **Plan**. ⇧⌘P and ⇧⌘M still work.

### Lists at full width

**5. Mac: a list is as wide as the window until you open a note.**
- Before: **Today**, **Weekly review**, **All actions**, **Search**, **Done**, **Deleted**, **Recent**, **Tags**, **Projects**, **Areas**, **Resources**, **Archive** and **Work** were a narrow column (220 to 280 points) with an empty "New…" panel beside it.
- Now: these screens use the whole width of the window.
- When you open a note, the list narrows to a column and the note opens beside it, as before.
- To get the full width back, close the note: the **Close** button (a small cross) in the note's toolbar, or **Go › Close Note** (**⌃⌘↑**, beside Back and Forward on ⌃⌘← and ⌃⌘→).
- **Inbox**, **Calendar**, **Plan**, **Templates**, **Snippets**, **Aspirations** and **Goals** keep their two parts side by side as before, because the right side has real content there (the day, the editor, the chain).
- What this costs: with no note open, the **+** **New** button is no longer over a narrow column. It stays in the toolbar and on ⌘N.

### One search

**6. Mac: one search field, on every screen.**
- Before: a field in the toolbar, a **Search** row in the sidebar, and a small **Search notes** field at the top of each list.
- Now: one field in the toolbar, on every screen. Type in it and the **Search** screen opens with your words. **⇧⌘F** still jumps to it.
- The small **Search notes** field at the top of each Mac list is gone. To search only in the **Archive**, tick **Archive** in **Search**, as on the iPhone since build 312.
- **Search the daily notes** in the **Calendar** and **Find a tag** in **Tags** are unchanged.
- The iPhone is unchanged. The iPad keeps its sidebar **Search** row and its list fields.

**What did not change.** Your notes, tasks, backups and sync. The colours of build 310 and the icons of build 311. The whole iPhone. Dragging a note, the Map window, and every setting.

**The version.** It shows as "PARAGON 1.0 (314)".

## Build 313 · 13 November 2026

**The same app as build 312, sent again.** Apple received the iPhone half of build 312 on 12 November at 22:29 and did not finish preparing it in more than two hours (the Mac half was ready after a few minutes). Nothing in the app changed: everything listed under build 312 below is in build 313. Only the number is new: it shows as "PARAGON 1.0 (313)".

## Build 312 · 12 November 2026

**Fewer taps on the iPhone: the things you do every day are closer, and the small picture buttons have words.** This is round 6 of the premium review. Round 1 was build 307, round 2 was build 308, round 3 was build 309, round 4 was build 310, round 5 was build 311. This round is about the way through the app, mostly on the iPhone. Unlike rounds 3 to 5, some things work differently now. Each one is listed here, and where a change costs you something, it says so.

"Taps" means how many times you touch the screen to get something done. Fewer is better.

**Before (build 311).**
- On the iPhone, **Week** in **Plan** moved you to **Browse › Calendar**. The **Browse** tab lit up, and the back arrow led to **Browse**, not to your plan.
- On the iPhone, the only way to put an action on an hour in **Plan** was to hold it and drag it.
- On the iPhone, the **+** for a new thought was a small circle at the top left, the place that is hardest to reach with one hand.
- On the iPhone, the capture screen had two **Cancel** buttons, and a wide **Save** at the foot.
- On the iPhone, finding a note took 3 taps and a scroll: **Browse**, scroll down, **Search**, then the field.
- On the iPhone, a note you used lately took 3 taps: **Browse**, **Recent**, the note.
- On the iPhone, **Settings and Help** was only the last row of **Browse**, under 16 other rows.
- On the iPhone, filing an Inbox line took 4 taps: the line, **File it**, **Move to**, the project.
- In **All actions**, the **Waiting for** list was behind a small hourglass with no name, beside a filter picture with no name.
- The three round buttons at the top of **Today** were pictures only: a calendar, a cup and a moon.
- **Move to Archive** in the Mac note toolbar was a picture only.
- The **Weekly review** opened with every part folded the first time, and later with the parts you had opened the time before.
- **Start the day** and **Close the day** showed the same paragraph of explanation every day.
- A tap on the sync ring synced at once. Its other choices opened only when you held it, and nothing said so.
- Every task with no time showed the dashed **How long?** button, in every list.
- A project, a goal, an area and a resource opened with the grey settings block showing. On the iPhone it took about half the screen.

### Plan

**1. iPhone: the week opens inside Plan.**
- Before: **Week** moved you to **Browse › Calendar**. The **Browse** tab lit up, and the back arrow led to **Browse**.
- Now: the week slides in inside the **Plan** tab. The title says **Plan the week**. The **Plan** tab stays lit. The back arrow returns to your day.
- The Mac, the iPad and **Browse › Calendar** are unchanged.

**2. iPhone: tap an action in Plan to give it a time.**
- Before: you held a tile under **Actions** and dragged it onto an hour. The hint said "Hold one, then drag it onto an hour under Time blocks."
- Now: tap the tile. A small menu opens with the action's name as its title, and three choices: **Next free time**, **Pick a time…** and **Cancel**. That is 2 taps.
- **Next free time** adds a block and says "Added to your plan at 14:15." (with the real time). The block is as long as the task's own time, or 60 minutes when it has none. It starts at the time it is now, rounded up to the quarter hour, or at 06:00 on another day. It never lies on a block, a calendar event or a task with a time of day. It looks for room until midnight.
- When there is no room, nothing is placed, and it says "No free time left on this day. Pick a time instead."
- **Pick a time…** opens the **New block** sheet, the same one as **+ Block**. The action's name, its length and the next free start are already filled in.
- The hint now says "Tap one for a time, or hold and drag it onto an hour." Dragging still works as before.

**3. iPhone and iPad: the last button in the Plan row has a menu.**
- Before: the last button in the row at the top of **Plan** was a calendar picture with no name.
- Now: it is the three small rings that mean "more". It opens a menu with one line, **Blocks in Apple Calendar**.
- The day arrows, **Today**, **+ Block** and **Week** are unchanged. The Mac toolbar is unchanged.

### Capture

**4. iPhone: a round + button near your thumb.**
- Before: a small **+** in a circle at the top left of the screen.
- Now: a round **+** button, 54 points wide, at the bottom right, just above the tab bar. It is a white hand-drawn plus on the leaf green of the **Inbox**, with a soft shadow.
- It is on **Today**, **Actions** and **Inbox**. It is not on **Plan** or **Browse**. **Plan** keeps its own small **+**.
- It opens the same **New** screen, with **Inbox** already chosen.
- On those three tabs the small **+** at the top left is gone.
- It hides while the keyboard is up. A list scrolls its last row clear of it. It is only on the first page of each tab, never over an open note.
- The number of taps is the same. They are now where your thumb is.

**5. iPhone: the capture screen has one Cancel and one Save.**
- Before: two **Cancel** buttons, one at the top and one at the foot, and a wide **Save** at the foot.
- Now: one **Cancel** at the top left and one **Save** at the top right, in the full leaf green of the **Inbox**.
- **Save** is never grey. If you press it with nothing written, the screen says "Write something first" at the top for 2.5 seconds.
- The Mac and the iPad are unchanged.

### Browse

**6. iPhone: search is at the top of Browse.**
- Before: **Browse**, scroll down, **Search**, then the field. That is 3 taps and a scroll.
- Now: the first thing on **Browse**, above "Goals and PARA", is a search field with a magnifier and the words **Search notes**. Tap it and the **Search** screen opens with the keyboard up. That is 2 taps.
- There is one search now. The **Search** row lower down in **Browse** is gone.
- What this costs: on the iPhone the **Search notes** field that showed when you pulled a list down is gone from all note lists (**Projects**, **Archive**, **Areas**, **Resources**, **Inbox**, **Actions**, **Done**, **Deleted** and the others). To search only in the **Archive**, tick **Archive** in **Search**.
- **Search the daily notes** in the **Calendar** and **Find a tag** in **Tags** are unchanged. The Mac and the iPad keep the field in their lists.

**7. iPhone: the notes you used last are at the top of Browse.**
- Before: **Browse**, **Recent**, then the note. That is 3 taps.
- Now: under the search field is one line with up to 5 small capsules: the notes you opened last, newest first. The line slides sideways. Each capsule has the icon and the colour of its part and the note's name. A daily note shows its date. That is 2 taps: **Browse**, then the capsule.
- When you have opened nothing yet, the line is not shown.
- What this costs: the **Recent** row is gone on the iPhone. The full list of 40 notes and its **Clear** button are on the Mac only now.
- The group that held **Search** and **Recent** now has 5 rows: **Calendar**, **Weekly review**, **Map**, **Done** and **Deleted**. Before it had 7.

**8. iPhone: a gear for Settings, and Help first.**
- Before: the only way to **Settings** was **Settings and Help**, the last row of **Browse**, under 16 other rows.
- Now: a gear at the top right of **Browse** opens **Settings**. No scrolling. The **Settings and Help** row at the foot of **Browse** is still there too.
- On the iPhone **Settings** now opens with **Help** first: **How it works**, **Words in PARAGON** and **Version history**. Then **Vault** and the rest, as before. The order on the Mac and the iPad is unchanged.

### Inbox and Actions

**9. iPhone: File it opens your projects at once.**
- Before: 4 taps. The line, **File it**, **Move to**, the project.
- Now: 3 taps. The line, **File it**, the project. **File it** lists your projects, then your areas. With none it says "No project or area yet".
- Hold the line for everything else, as before: **Move to**, **Turn into a note**, **Block time for this…**, **Remove the date**, **Rename…** and **Delete**.
- The Mac is unchanged.

**10. iPhone and Mac: Actions | Waiting for.**
- Before: the **Waiting for** list was behind a small hourglass button with no name. Beside it was a filter picture with no name. Under the title was the line "Every open action".
- Now: one row with a switch of two halves and a button. The switch reads, for example, **Actions 3 | Waiting for**: the number of open actions is inside it. When lines are waiting it reads **Waiting for 2**.
- The button says **Filter**. It shows the boxes **When**, **Mark** and **Tags**, and folds them away. It is there only on the **Actions** half.
- Only while a box is ticked, a second line shows the ticked boxes, a count such as "2 of 5", and **Clear**.
- The hourglass, the filter picture and the line "Every open action" are gone.
- On the iPhone the words of the chosen half are in the green of **Actions**.

### Words on the picture buttons

**11. iPhone and Mac: the three buttons on Today have a word.**
- Before: three round white buttons with a picture only: a calendar, a cup and a moon.
- Now: each has one tiny word under it: **Note**, **Start** and **Close**.
- The pictures and the places are unchanged. The band is about 13 points taller.

**12. Mac: Move to Archive has a word.**
- Before: **Move to Archive** in the note toolbar was a picture only, the archive box with an arrow.
- Now: the word **Archive** is beside the picture. The drawing is unchanged.
- The iPad keeps the picture alone.

### The daily and weekly steps

**13. iPhone and Mac: the Weekly review opens where there is something to do.**
- Before: every part was folded the first time. After that PARAGON opened the parts you had opened the time before.
- Now: each time you come in, only the first part that has something to do is open. When nothing is left, no part is open.
- While you are there, the parts you open and fold stay as you leave them.
- A part with nothing left has a hand-drawn tick after its heading.
- Steps 7 and 8 and **Projects with no goal** never get a tick and never open by themselves. For steps 3 to 6, "something to do" means the goals, projects or areas that need attention. They are the numbers in the orange capsules.
- What this costs: the review no longer remembers which parts were open the last time.
- On the iPhone the three orange capsules at the top are now one under the other, with words, as on the Mac: "1 project needs attention". Before, the iPhone showed a picture and a number only.

**14. iPhone and Mac: Start the day and Close the day explain themselves 3 times, then stop.**
- Before: both screens showed a paragraph of explanation every day. It pushed your tasks down the screen.
- Now: the paragraph is shown the first 3 times you open the screen. Each screen counts for itself.
- From the 4th time there is only a small hand-drawn info mark, called **What to do here**. Tap it to show the paragraph, and again to hide it.
- The one-line hints under the fields are unchanged.

### Calmer lists

**15. iPhone, iPad and Mac: the sync ring says what it means, and one tap opens its choices.**
- Before: the words at the ring were a time, such as "10:05", or "Not synced yet".
- Now: "Not synced" before any sync. After a sync: "Synced just now" (under 1 minute), "Synced 5 min ago", "Synced 3 h ago" (under 24 hours), then the date, "Synced 2026-11-09".
- "Syncing", "iCloud" and "1 conflict" or "2 conflicts" are unchanged.
- Before: a tap synced at once. The other choices opened only when you held the ring (a right-click on the Mac).
- Now: one tap opens a menu. On the Mac, one click on the ring at the foot of the sidebar opens a small panel. Both show **Sync now**, **Show me what would change…**, **Last sync report…** (only when there is a report), a line, and **Sync settings…**.
- What this costs: **Sync now** is 2 taps now. Before it was 1.
- The ring in the Mac menu bar keeps its short words.

**16. iPhone and Mac: "How long?" is asked only where time matters.**
- Before: every task with no time showed the dashed **How long?** button, in every list.
- Now: it is shown only in **Start the day** and in the **Actions** column of **Plan**.
- Everywhere else (**Today**, **Actions**, the pages of projects and notes, **Close the day**, **Inbox**, **Weekly review**) a task shows its time only when it has one.
- To give a task a time in those places: hold the task (right-click on the Mac) and choose **How long**.
- What this costs: **Focus on this** was in the list under the **How long?** button. For a task with no time, outside **Start the day** and **Plan**, it is now only in the menu that opens when you hold the task (right-click on the Mac). It is the first line there.
- With **Use task times** off in **Settings**, no time is shown anywhere, as before.

**17. iPhone and Mac: the settings block is folded away.**
- Before: a project, a goal, an area and a resource opened with the grey block of lines such as `type:` and `status:` showing. On the iPhone it took about half the screen.
- Now: the block is folded on every note. One line, **Settings block hidden**, opens it.
- Build 312 folds it once, the first time it starts. If you open the block after that, it stays open.
- Nothing was taken away. The block is still in the file, and the buttons at the top of the note still write into it.

**Not in this build.** Two findings of this round are for the Mac only and wait for round 7: lists that use the whole width of the Mac window, and a shorter Mac sidebar in the same order as the iPhone. The Mac part of search (the search field in the toolbar on every screen) waits for round 7 too. Pulling down on **Today** to search was not built.

**What did not change.** Your notes, tasks, backups and sync. The colours of build 310 and the icons of build 311. Dragging an action onto an hour in **Plan**. Everything on the Mac that is not named above.

**The version.** It shows as "PARAGON 1.0 (312)".

## Build 311 · 12 November 2026

**Icons you can tell apart: every icon in PARAGON was looked at, and the ones that looked alike, were too thin or were too small were drawn again.** This is round 5 of the premium review. Round 1 was build 307, round 2 was build 308, round 3 was build 309, round 4 was build 310. Nothing works differently. Only the icons changed, and the choices in the icon picker.

The numbers such as "1.3 points" say how thick the line of an icon is on the screen. A thicker line is easier to see.

**Before (build 310).**
- **Move to Archive** in the Mac note toolbar was two icons, one on top of the other: an arrow on top of a box. It was twice as tall as the buttons beside it.
- The **Actions** tab on the iPhone and **All actions** in the Mac sidebar showed an empty ring. The same ring also meant an open task, and **Active**.
- The **Browse** tab on the iPhone showed four squares. **Areas** shows four squares too.
- **Plan** and **Time blocks** showed a calendar page with a tiny clock. It looked like **Calendar**.
- The app icon was a gradient with four coloured tiles, a gold frame, a white frame and a filled star.
- Every icon was 16 points, whatever stood beside it: a 26-point title, normal text or small grey words. About 32 places asked for another size and did not get it.
- Small icons had thin lines: 0.7 points on the small tick in **Search**, 0.8 to 0.95 in the **Calendar**, 1.0 in the widgets and 1.1 in the sync ring.
- The icon picker offered 134 hand-drawn icons and about 305 of Apple's symbols.
- **Templates** showed a page with a tiny gear. At the size of a list row the gear was a blob.
- **More** (the **…** on a note) was three specks.
- **Weekly review** showed a tick with lines. It looked like **Snippets**.
- The four colour dots on the palette of the **Icon…** chip were filled blobs.
- One icon stood for different things: the hourglass, the stopwatch, a bare dash and a bare cross each had more than one meaning.
- Five ticks were typed "✓" characters, not drawn icons.
- On the **New** screen the kinds you had not picked were pale icons on pale discs, at under half strength.
- The central AMS Icon Library folder held 50 icons.

**1. Move to Archive is one drawing.**
- Before: two icons stacked, an arrow on top of a box, twice as tall as its neighbours in the Mac note toolbar.
- Now: one drawing, the archive box with a small arrow going into it. It is as tall as the buttons beside it.

**2. Actions is a ticked list. The ring is an open task.**
- Before: the **Actions** tab on the iPhone and **All actions** in the Mac sidebar showed an empty ring, the same ring as an open task and **Active**.
- Now: both show a ticked list.
- The ring is an open task. It also stands for the status **Active** and for a choice you have not picked.
- A count of open tasks, such as "3 open" in the **Weekly review**, shows the ring.

**3. Browse is a folder.**
- Before: the **Browse** tab on the iPhone showed four squares, the same as **Areas**.
- Now: a folder.
- **Areas** keeps the four squares.

**4. Plan and Time blocks show a day line with two blocks.**
- Before: a calendar page with a tiny clock. It looked like **Calendar**.
- Now: an upright day line with two blocks on it.

**5. A new app icon.**
- Before: a gradient with four coloured tiles, a gold frame, a white frame and a filled star.
- Now: flat dark slate with one white line drawing: a tick and three squares. They are the four PARA boxes, and the first one is done.

**6. Icons take their size from the text beside them.**
- Before: every icon was 16 points, whatever stood beside it. About 32 places asked for another size in vain.
- Now: an icon beside normal text is 16 points, as before. Beside small text it is 12 points, and beside the largest title 32 points. The sizes in between follow the text in the same way.
- When you make text larger in the iPhone's settings, the icons beside text grow with it. Before, they stayed the same.
- Icons inside buttons that have no words, in the bars at the top of a screen and in boxes of a fixed size keep their size when text is made larger.

**7. One line weight, and never thinner than 1.3 points.**
- An icon of 16 points or more is drawn as before: one line of 1.9 on a grid of 24.
- An icon smaller than 16 points now keeps a line of 1.3 points on the screen. It never gets thinner.
- Before, the line got thinner with the icon: 0.7 points on the small tick in **Search**, 0.8 to 0.95 in the **Calendar**, 1.0 in the widgets, 1.1 in the sync ring.

**8. The icon picker shows only hand-drawn icons.**
- This is **Icon…** on a project, an area, a goal or a resource.
- Before: 134 hand-drawn icons and about 305 of Apple's symbols.
- Now: only the 134 hand-drawn icons. Apple's symbols are no longer offered.
- A note that already has an Apple symbol keeps it until you change it.
- The clear cross in the picker's search box is hand-drawn too.

**9. Templates is two pages.**
- Before: a page with a tiny gear. At the size of a list row the gear was a blob.
- Now: two pages, one behind the other.

**10. More is three small rings.**
- This is the **…** on a note.
- Before: three specks.
- Now: three small rings, about twice as easy to see.

**11. Weekly review is round arrows with a tick.**
- Before: a tick with lines. It looked like **Snippets**.
- Now: round arrows with a tick.

**12. The palette on the Icon… chip.**
- Before: its four colour dots were filled blobs.
- Now: the four dots are points of the line, like every other icon.

**13. One icon, one meaning.**
- Waiting: the hourglass, and nothing else. It is the **Waiting for** switch in **All actions** and the "2 waiting" on a project.
- A time of day on a task: a plain clock face. Before: the stopwatch.
- **Dropped**, and "Reminders deleted" in the sync report: a dash in a ring. Before: a bare dash.
- **Missed** and cancelled: a cross in a ring. Before: a bare cross.

**14. Typed ticks are drawn ticks.**
- Before: five ticks were the typed character "✓": in the task time menu, in the repeat menu, the done count in the **Calendar**, and one in the note editor.
- Now: all five are the hand-drawn tick.

**15. New: the kinds you have not picked are clear.**
- This is the row of kinds on the **New** screen: **Aspiration**, **Goal**, **Project**, **Area** and **Resource**.
- Before: the kinds you had not picked were pale icons on pale discs, at under half strength.
- Now: they are drawn in the full line colour on a clear ground, inside a thin grey outline.
- Only the kind you chose has the filled disc and the coloured frame.

**16. The AMS Icon Library folder is complete.**
- Before: the central AMS Icon Library folder held 50 icons.
- Now: it holds all 221 drawings: 134 hand-drawn icons, 69 app marks and 18 control marks, with the Day / Night sheet. It was built again from the shared icon package.
- The sun of **Today** and the parcel box are now the very same drawings as the library's sun and box.

**Left as it is.** Apple's own back arrow, the small arrows at the end of a row, the fold triangles, the search field and the sidebar button stay Apple's. They belong to the frame the iPhone and the Mac draw, not to PARAGON.

**Under the hood.**
- The shared icon package has 3 new app marks (folder, person, clock) and 2 new control marks.
- One new rule with a small test: the size of an icon and the weight of its line.

**What did not change.** Your notes, tasks, backups and sync. Every button is in the same place and does the same thing. The colours of build 310. The words. An icon you chose for a note.

**The version.** It shows as "PARAGON 1.0 (311)".

## Build 310 · 12 November 2026

**Colours you can read, by day and by night: every button, band, row and small grey word was measured, and the weak ones were made stronger.** This is round 4 of the premium review. Round 1 was build 307, round 2 was build 308, round 3 was build 309. Nothing works differently. Only colours changed, and on the iPhone the page, the cards and the top of the list screens.

The numbers such as "4.3 to 1" say how well words can be read on what is behind them. 1 to 1 cannot be seen. 4.5 to 1 is the usual mark for small text. A higher number is easier to read.

**Before (build 309).**
- On the Mac, **Done** in **Start the day** and **Close the day** turned grey like **Cancel** when the window was behind another window. At night, when it had colour, it was white words on a bright shade (2.0 to 1).
- While **Save** could not act yet, its word nearly vanished (1.1 to 1 on the iPhone, 1.4 to 1 on the Mac).
- On the Mac at night, the chosen row in the sidebar had white words on a bright shade (**Projects** 2.2 to 1, **Today** 2.8 to 1). Its count could not be seen (1.3 to 1).
- At night the band at the top was a dull, dusty colour (**Today** #6F5E94), and the icons on the three round white buttons were pale (2.0 to 2.7 to 1).
- The faintest grey words were #C5C5C7 on white by day (1.7 to 1) and #464649 on black at night (2.2 to 1).
- Helper sentences and small labels were Apple's grey (3.4 to 4.0 to 1 by day).
- On the iPhone the chosen tab, the links and many buttons were Apple's blue, which belongs to no part of PARAGON.
- The **Inbox** was amber (#B0631A by day, #E8A053 at night), nearly the same as the orange blocks in **Plan**.
- The small words in capsules measured 3.2 to 4.0 to 1 by day.
- The **Start the day** orange #D4640A measured 3.7 to 1 as words on white.
- On the iPhone the cards were plain white on Apple's grey by day, and plain grey on pure black at night.
- The number on the **Inbox** tab was Apple's red.
- On the iPhone only **Today** and an open note had the band in their colour.
- In lists that mix parts, a row showed only a small dot, 8 points.

**1. The main button is PARAGON's own, and never grey.**
- Every button that does something (**Done**, **Save**, **Add**, **Set**, **Make task** and the others) is now PARAGON's own filled button, not Apple's.
- It is filled in the deep day shade of its part, with white words. It looks the same by day and at night.
- On the Mac it no longer turns grey when the window is behind another window.
- **Done** in **Start the day** is #B35300 (white words 5.1 to 1). **Done** in **Close the day** is #6E3A86 (8.0 to 1). Other buttons take their part's day shade (4.5 to 6.4 to 1).
- A button that belongs to no part, such as **Set** in the date window, is purple #6B4EA8.

**2. A button that cannot act yet keeps a word you can read.**
- Before: 40 % of the colour with white words, 1.1 to 1.4 to 1.
- Now by day: the same pale fill, 40 %, with the word in the part's colour, 30 % deeper. For example **Save** in **Projects**: 4.8 to 1.
- Now at night: a 30 % fill with the word in the part's bright night shade.

**3. The chosen row in the Mac sidebar, at night.**
- Before: the bright night shade with white words, for example **Projects** #78BD95 (2.2 to 1).
- Now: the deep day shade, the same as by day, with white words and a white count. **Projects** #2E7D5B, **Today** #6B4EA8, **Goals** #8F6E10, **Weekly review** #1E7F84. White words measure 4.5 to 6.4 to 1.
- By day the row looks as before. The count on it is now white there too.

**4. The band at night.**
- Before: the bright night shade made darker with 30 % black, for example **Today** #6F5E94.
- Now: the deep day shade, running to 80 % of itself over black towards the bottom right. **Today** runs from #6B4EA8 to #563E86, **Projects** from #2E7D5B to #256449, **Goals** from #8F6E10 to #72580D. White words measure 4.5 to 10 to 1.
- The icons on the three round white buttons on **Today** are now always the deep day shade, by day and at night: the calendar #6B4EA8, the cup of **Start the day** #B35300, the moon of **Close the day** #6E3A86. At night they were #A98FE0, #FFA23A and #C79AE0 on white (2.0 to 2.7 to 1).
- The band by day is unchanged.

**5. The faintest grey words can be read.**
- These are the hours down the side of **Plan** and **Calendar**, the project's name in a task chip, and "Nothing planned".
- By day: #C5C5C7 → #737A86 (1.7 to 1 → 4.3 to 1).
- At night: #464649 → #8B93A0 (2.2 to 1 → 6.8 to 1).

**6. Helper sentences and small labels are darker by day.**
- Helper sentences, the second line of a row and small labels now use PARAGON's own soft grey: #5C6470 by day (6.0 to 1) and #A9B1BC at night.
- Before, they were Apple's grey: #8A8A8E and #7F7F7F on the iPhone, #808080 on the Mac (3.4 to 4.0 to 1 by day).
- This was changed in about 240 places. Before, PARAGON's grey was used in 13 places.

**7. No Apple blue on the iPhone.**
- The chosen tab at the bottom now has the colour of its screen: **Today** and **Plan** purple, **Actions** green, **Inbox** leaf green. Before, it was Apple's blue on every tab.
- Links and buttons on a screen have that screen's colour. For example "This week" and "Open day" in **Calendar** are purple, and the **+** on **Goals** is gold.
- **Browse**, **Settings** and anything that belongs to no part are purple: #6B4EA8 by day (6.4 to 1), #A98FE0 at night (7.7 to 1). Purple is the colour of **Today**, the first screen.

**8. The Inbox is leaf green.**
- Before: amber, #B0631A by day and #E8A053 at night.
- Now: leaf green, #5E7D12 by day (4.8 to 1 on white) and #B4D25A at night (12 to 1).
- **Snippets** and **Quick capture** change with it, and so does the Inbox number in the **What is waiting** widget.
- Why: the amber was nearly the orange of the blocks in **Plan**. At night the two could not be told apart, and on the iPhone the two tabs are neighbours. Leaf green is used by no other part.
- The orange of **Plan**, the orange of **Start the day** and the golds are unchanged.

**9. The small words in capsules are deeper by day.**
- A capsule is the small rounded label: a count beside a heading, a status such as **On hold**, "0 due today".
- By day its words are now a quarter (25 %) deeper than the part's colour. For example green #2E7D5B → #225E44, orange #D4640A → #9F4B08.
- Before: 3.2 to 4.0 to 1. Now: 5.1 to 8.8 to 1.
- The fill of the capsule (14 % of the colour) and the night look are unchanged.

**10. Orange words on white are one step deeper.**
- Where the **Start the day** orange is written as words on white, it is now #B35300 (5.1 to 1). Before it was #D4640A (3.7 to 1). For example the headings in **Start the day** and the word **Done** at the top of that screen on the iPhone.
- The same rule makes two more colours one step deeper where they are written as words by day: the orange of **Plan** (was 4.3 to 1) and the slate blue of the now-line (was 4.4 to 1).
- Fills and icons keep #D4640A. Night is unchanged (#FFA23A, 8.5 to 1).

**11. iPhone: the page and the cards carry colour, as on the Mac.**
- Before: white cards on Apple's grey page by day (#F2F2F7), and grey cards (#1C1C1E) on pure black at night.
- Now the page is #F3F5F8 by day and #15181C at night.
- A card is white with 7 % of its part's colour by day, and #1E2228 with 13 % of its part's colour at night. For example at night a card on **Today** is #302E40 and a card in **Projects** is #263632.
- This is the same rule as the panels on the Mac.

**12. iPhone: the number on the Inbox tab is not red.**
- Before: Apple's red. In PARAGON red means overdue or danger.
- Now: a white number on the Inbox's leaf green.

**13. iPhone: every list screen opens with its colour.**
- Before: only **Today** and an open note had the band. **Inbox**, **Plan**, **Actions**, **Goals**, **Projects**, **Calendar** and **Weekly review** opened with a plain black or white title.
- Now every list screen opens with the slim band that **Today** has: one row, in the part's deep colour, with a count or the date in white.

**14. Lists that mix parts show the part's icon.**
- In **Search**, **Recent**, **Done** and the **Map**, a row now shows the small icon of its part in the part's colour. Before, it showed a plain dot, 8 points.
- Why: for someone who sees red and green poorly, or on a dim screen, some of the dots looked the same (**Projects** green, **Areas** pink and **Archive** grey; **Resources** blue and **Calendar** purple). The icon tells them apart without colour.
- A list of one part only keeps its dot.

**15. The colour families are written down.**
- Nothing changed here. Some parts share one colour on purpose, and this is now written in the look document:
  - **Today**, **Calendar** and **Plan**: purple.
  - **Resources**, **Recent**, **Templates** and **Search**: blue.
  - **Goals** and the **Map**: gold.
  - **Projects** and **All actions**: green.
  - **Weekly review** and **Done**: teal.
  - **Areas** and **Tags**: pink.
  - **Inbox** and **Snippets**: leaf green.
- The lilac of **Close the day** stays as it is. It is one family with the purple of **Today**, and its moon icon tells the two apart.

**16. The look document matches the app.**
- `Docs/Look.md` now lists only the colours and rules that PARAGON really uses. It has a new part, **The steps of a colour**, which says which shade of a colour is used where.
- A new small data test (`ShadeRuleTests`) checks the numbers: white words on every filled button and band, coloured words on white, and the words in a capsule.

**17. Fixed on the Mac: a group name on two lines in Projects is no longer cut.**
Before: when the name of an aspiration or goal above a group of projects needed two lines ("Be able to hike with Anna at the age of 80"), the top of its round badge was cut off and the line under the heading ran through the tails of the letters on the second line. Now: the heading has 8 points of room above and below (it had 4), so the badge is whole and the line sits under the words. You sent the picture on 2026-11-12.

**What did not change.** Your notes, tasks, backups and sync. Every button is in the same place and does the same thing. The colours of the other parts (green, pink, blue, gold, purple, teal, the two oranges, lilac). The band by day. The capsules at night.

**The version.** It shows as "PARAGON 1.0 (310)".

## Build 309 · 12 November 2026

**One date style and plain words: PARAGON now writes every date one way, and says things in plain words.** This is round 3 of the premium review. Round 1 was build 307, round 2 was build 308. Nothing works differently. Only the words and the way dates are written changed.

**Before (build 308).**
- Dates were written in many ways: "2027-08-15" in one place, "Thursday, 12 November" in another, "Thu 12 Nov", "Fri 6 Nov", "20 October", "9 Nov", and "20261112" as the name of a daily note.
- Many dates and times followed the region set on the device. The same day could look different on the iPhone and on the Mac, and a time could show as "2:30 PM".
- The Mac calendar said "v. 46" for the week. That is a Swedish short form in an English app.
- The date in the purple band on **Today** was cut off on the Mac ("Thursday, 12 No…").
- A daily note on the Mac showed a "#" before its date.
- The iPhone told you to "right-click" and to press ⇧⌘N. The Mac told you to "long-press".
- Settings showed a computer link under **Quick capture**.
- One thing had several names: "Plan", "Plan the day" and "Time Blocks" for one screen; "New Entry" and "Capture"; and the buttons that add were called Add, Make and Create.
- Some small labels were hard to understand: "time?", "Not yet", "moved today", "To place", "Never looked at".
- Search and Snippets showed computer code first.
- "Nothing here" lines came in two sizes, some with a full stop and some without.
- Five picture buttons had no name for VoiceOver, and the widgets did not follow your text size.

**1. One date style everywhere.**
- A date is written like this: **2026-11-12**. Year, month, day.
- Where the weekday helps, it comes first: **Thursday 2026-11-12**. The full weekday, a space, the date. No comma.
- The weekday form is now in these places. Each one had its own form before:
  - The purple band on **Today**: "Thursday, 12 November" → "Thursday 2026-11-12".
  - The top line of **Start the day** and **Close the day**, and tomorrow's date in **Close the day**: "Thu, 12 Nov" → "Thursday 2026-11-12".
  - The day's heading in **Calendar**, and in **Plan**: "Thursday 12 November 2026" → "Thursday 2026-11-12".
  - Each day's heading in **Calendar › Week**: "Thu 12 Nov" → "Thursday 2026-11-12".
  - The seven days listed at the top of a weekly note: "Thu 12" → "Thursday 2026-11-12".
  - A day's card in **Done**: "Tuesday 14 October" → "Tuesday 2026-10-14". **Today** and **Yesterday** are still words.
  - The first line of the **Weekly review**.
  - The due line in **Quick capture**: "Due 15 September" → "Due Tuesday 2026-09-15". "Due today" and "Due tomorrow" are still words.
  - The next reminder in Settings, when it is not today or tomorrow: "Next reminder: Saturday 2026-11-14 at 07:30".
  - The small text that appears when you hold the pointer over a day in the month grid on the Mac, and what VoiceOver says for a day in **Calendar › Month**.
- The plain form is now in these places:
  - A finished project: "Done on 21 October" → "Done on 2026-10-21". In the **Projects** list: "Ended 20 October" → "Ended 2026-10-20".
  - The **Waiting for** list: "Follow up Fri 6 Nov" → "Follow up 2026-11-06".
  - Backups in Settings, **Last made** for the second copy, and the question before a restore: "12 Nov 2026 at 14:30" → "2026-11-12 14:30".
  - The sync line, see point 4.
- Target dates, deadlines and due dates on a row were already written "2027-08-15". They look the same as before.

**2. Months and weeks.**
- A month alone is written **2026-11**. This is the heading of **Calendar › Month** and of the month grid ("November 2026" before), and the months above the squares in **Done** ("November" before).
- A week is **Week 46**. The line under the day in the Mac calendar said "v. 46 · nothing planned". It now says "Week 46 · nothing planned".
- The heading over the seven days in **Calendar › Week**, and the week's name between the arrows in step 7 of the **Weekly review**: "Week 46, 9 Nov – 15 Nov 2026" → **Week 46 · 2026-11-09 – 2026-11-15**.
- "Goal for week 45" and "week 41" inside a sentence are unchanged.

**3. Times are always 24 hours, and always English.**
- A time is written **14:30**, on every device, whatever the region of the device says. Before, a device set to a 12-hour clock showed "2:30 PM".
- This holds for calendar events, plan blocks, time blocks, the hours down the side of the day's schedule ("09:00", "10:00"), the sync time, the sync report, and the test lines of the reminders ("Delivered by the iPhone at 07:30:05").
- Weekdays are always English: "Thursday", or "Thu" where there is little room. The seven letters over the month grid are always M T W T F S S. Before, they followed the language of the device.

**4. The sync line.**
- After a sync on an earlier day the line said "Synced 9 Nov at 21:40". It now says **Synced 2026-11-09 at 21:40**. The short word beside the sync ring said "9 Nov". It now says "2026-11-09".
- "Synced at 21:40" (today) and "Synced yesterday at 21:40" are unchanged.
- Before the first sync, the word beside the ring said "Not yet". It now says **Not synced yet**.

**5. Daily and weekly notes have a readable name.**
- The name of a daily note in the top bar, and its row in **Recent** and in other lists, showed "20261112". It now shows **Thursday 2026-11-12**.
- A weekly note showed "2026-W46" there. It now shows **Week 46 · 2026**.
- The files keep their names: `20261112.md` and `2026-W46.md`.
- The heading that PARAGON writes into a new daily note is unchanged, for example "# Thursday, 12 November 2026". The same holds for a new weekly note ("# Week 46, 9 Nov – 15 Nov 2026"). That heading is part of your note, so PARAGON leaves it alone. Your old notes are not touched.

**6. Two Mac fixes.**
- The date in the purple band on **Today** was cut off. On the Mac it now has a line of its own, under the title and the three round buttons, and uses the whole width of the band. On the iPhone it stays in one row beside the buttons.
- A daily note on the Mac showed "#" before its date while you only read it. Now every "#" and "**" is hidden while the cursor is not in the note. Click into a line and the signs of that line show, so you can change them. The iPhone already did this.

**7. Each device shows only its own words.**
- On the iPhone and the iPad: **Tap** and **Hold**. On the Mac: **Click** and **Right-click**. Never both in one sentence.
- Weekly review, **Due for a look**: "Right-click a row (long-press on the phone) for **I looked at it today**" → "Hold a row for **I looked at it today**" on the iPhone, "Right-click a row for…" on the Mac.
- Inbox, **File it**: "Click where it should go" → "Tap where it should go" on the iPhone.
- The Map: "Click a box…" → "Tap a box to see what it serves and what serves it, and to open its note" on the iPhone.
- The empty **Waiting for** list no longer names both devices.
- **Projects**: "Press and hold a project and choose Serves" → "Hold a project and choose Serves" on the iPhone.

**8. Settings in plain words.**
- **Quick capture**: the computer link ("amspara://capture?…") is gone from Settings. It is now in **How it works**, under **Quick capture**. On the iPhone the line says "Use Share › PARAGON from any app". On the Mac it says "⇧⌘N opens quick capture. A Shortcut can add to the Inbox from other apps: see How it works."
- **Morning reminder** and **Evening reminder**: the test button said "Send one in 10 seconds". It now says **Try it now**.
- **Vault**: **Close vault** is on a line of its own. Before, the red words sat right beside **Choose folder…**.
- **Reminders sync**: "Sync tasks in Area notes" → "Sync tasks in area notes".
- **Apple Calendar**: "…the time blocks you add in the Time Blocks section" → "…the time blocks you add in Plan".

**9. One name for each thing.**
- **Plan** is the name of the screen everywhere: the row in the Mac sidebar ("Time Blocks" before), the title of its window ("Plan the day" and "Time Blocks" before), and the **Go** menu ("Plan the Day…" → "Plan…"). The iPhone tab was already **Plan**. The lane inside the screen is still called **Time blocks**.
- **New** is the name of the screen that adds something ("New Entry" before). The menu says "New…", and the **+** button is called **New**.
- The sixth button in **New** is **Inbox** ("Capture" before), because the line lands in the Inbox.
- **Add** and **Save**. A button that adds one thing at once says **Add**: a new tag ("Make" before) and a new work note ("Create" before). A screen with fields to fill in ends with **Save**: **New**, a new template, and a note made from a link ("Create" before). That last screen is now called "Add this note" ("Make this note" before).
- The small help texts on the Mac say "Add a new project…" and "Add an hour's block for this" ("Make…" before). The empty Map says "Add a goal…" ("Create a goal…" before).
- **Close the day** says "Nothing was planned in **Plan** today" ("…in **Plan the day**" before).

**10. Clearer words on rows.**
- On a task with no task time: "time?" → **How long?**
- Weekly review, on a project or goal: "moved today" → **Changed today**, "moved 3d ago" → "Changed 3d ago". On an aspiration: "something moved today" → "changed today".
- At the top of a project or an area: "List" → **Reminders list:**.
- A note nobody has looked at: "Never looked at" → **Not looked at yet**.
- **Calendar › Week**, the tiles with no date: "To place" → **Not planned yet**.
- Weekly review, with one line in the Inbox: "1 open items to file…" → "1 open item to file into projects or areas".
- **Projects**, the **Done** heading: "Done 1 · 1 this year" said the same number twice. When the two numbers are the same, the heading now says "Done · 1 this year". "Done 6 · 4 this year" is unchanged.
- **Plan**, a day with no blocks: "no blocks yet" → "No blocks yet".

**11. Search and Snippets without code.**
- **Search**, the help list: the heading "The same thing, typed" is now **Examples**. Each example starts with plain words, for example "Everything overdue". The typed form ("due:overdue is:open") is under it, small and grey. Before, the code came first. Pressing an example still fills in the search.
- **Snippets**: the list shows each snippet in plain words, for example "Ask (who) to (what), tomorrow". Before, it showed "- [ ] Ask {{who}} to {{what}} >{{tomorrow}}". The snippet itself is unchanged, and so is what goes into your note.
- The two help texts in **Snippets** no longer say "## heading". They say each block has its name on the line above it.

**12. One style for "nothing here".**
- Every such line is now the same: small, grey, and with no full stop. For example "No events", "Nothing due", "Nothing due today", "Nothing planned", "No task was ticked off today", "Nothing is planned for tomorrow yet", "Nothing works towards this yet", "Nothing carries this tag any more", "No sync has run yet". The **Today's plan** widget on the Mac also lost its full stops: "No blocks planned today", "Click to plan the day", "Nothing more planned today".
- Before, some were in the larger text size and most ended with a full stop.

**13. Better for VoiceOver and for text size.**
- Five picture buttons now have a name that VoiceOver reads: **Previous day** and **Next day** in the Calendar, **Delete this one for good** in **Deleted**, **Open in Calendar** on an event, and **What you can write in a capture** in Quick capture.
- The text in the widgets now uses Apple's text styles, so it follows your text size. Before, it had fixed small sizes (8 to 10 points).

**What did not change.** Your notes, tasks, backups and sync. The names of the files. The dates you type in a note (`>2026-11-12`) and the stamps PARAGON writes there. The heading in a new daily or weekly note. How anything works.

**The version.** It shows as "PARAGON 1.0 (309)".

## Build 308 · 12 November 2026

**Safety round 2: eleven changes so that two devices can share one vault without losing a word, and so that a big vault stays quick.** This is round 2 of the premium review. Round 1 was build 307.

**Before (build 307).**
- If you typed in a note while your other device changed the same note, your text was always set aside as a "(conflict …)" copy, even when the two of you had changed different lines.
- When iCloud itself could not decide between two versions of a note, it parked one of them where no app shows it. PARAGON never looked there, so that version was out of sight.
- Two devices could each make a reminder for the same new task, and you saw the task twice in Reminders.
- All backups lived inside the notes folder, and held the notes only. Losing the folder lost the backups too, and pictures and sketches were in no backup.
- A new note with the same name as a Reminders list of your own quietly joined that list. A list was found by its name only.
- Choosing a folder opened it at once and set it up as a vault, whatever was in it.
- Every re-read of the vault read every note again, on the same thread as the screen. With many notes the app stopped for a moment each time.
- The sidebar counted the tasks of every note again each time it was drawn.
- A very long title could not be saved as a file. A rename that only changed capitals ("website" to "Website") was refused as "name already used".
- The sync and the screen shared one access to the vault.
- In a very large note, every key press restyled the whole note, and typing lagged.

**1. Typing on two devices at once: PARAGON merges when it can.**
- The editor now remembers which version of the note your text started from.
- If your other device changed the note while you typed, PARAGON compares three things: where you started, your text, and the other device's text.
- When the two of you changed **different lines**, both changes are kept in the one note, also when the lines are next to each other. Nothing is set aside, you are not asked anything and no message is shown.
- When you both changed **the same line**, nothing is guessed. Your text is saved beside the note as a copy named "… (conflict date time).md", as before, and the note shows the other version. The message is the one you know: "Trip" was changed outside the app while you were editing it. Your version is saved as "Trip (conflict 2026-11-06 2040)" next to it; the note now shows the other version.
- The sync's own hidden mark on a task does not count as a change to that line. If a sync marks a task while you are typing a new task right under it, both are kept in the one note and no copy is made.
- Two copies made in the same minute are two files: the second gets " 2" after the time. One is never written over the other.
- A "(conflict …)" copy is left out of the Reminders sync for as long as it has that name, so its tasks do not show twice in Reminders.
- What you will notice: far fewer conflict copies. A tick on the phone and a new line on the Mac in the same note now simply both arrive.

**2. Versions that iCloud parked are found and shown to you.**
- When two devices save the same note at nearly the same moment, iCloud keeps one version and parks the other. No app shows the parked one by itself.
- PARAGON now looks for parked versions: after each re-read, for the notes that changed, and every 10 minutes for all notes. Each one is saved beside its note as "… (conflict date time).md", and iCloud's parked version is then marked as dealt with. A parked version that is the same as the note makes no copy.
- You are told. For one note: "Trip" was changed on two devices at the same time. The other version is saved as "Trip (conflict 2026-11-06 2040)" next to it. For several notes: 3 notes were changed on two devices at the same time. The other versions are saved next to them, with "(conflict …)" in their names.
- Nothing is merged or deleted for you here. Open the copy, take what you need, and delete it.

**3. No more twin reminders.**
- Each reminder PARAGON makes carries a PARAGON mark that says which task it belongs to. If a sync finds two reminders with the same mark (made by two devices for the same task), it keeps the older one and removes the twin. If the twin was ticked, the tick moves to the one that stays. A twin with a different title is not removed; it is treated as a reminder of your own. The sync report says: "Buy milk" was in Reminders twice; the extra one was removed.
- So that twins are not made in the first place: a task that has just arrived from your other device, with no reminder for it anywhere in Reminders, waits one sync before PARAGON makes a reminder for it. By then the other device's reminder has usually arrived too, and PARAGON links to it. If there still is none at the second sync, PARAGON makes it.
- What you will notice: a task written on the phone can take one sync longer to show in Reminders on the Mac. It no longer shows twice.

**4. A second backup outside the notes folder, now with pictures and sketches.**
- Until now every backup lived inside the vault folder. If that folder was lost, the backups went with it.
- Now PARAGON also keeps a second copy **outside** the notes folder. Settings has a new section, **Second copy, outside the vault**. Without any choice from you the copy is kept on this Mac (on the iPhone: on this iPhone), in the app's own storage. **Choose a folder…** puts it in a folder of your own instead, for example in Dropbox; the button is then called **Change folder…**, and **Keep it on this Mac** goes back. A folder inside the vault is refused. On the Mac, **Show in Finder** opens the place.
- The outside copy holds the notes, the settings **and the pictures and sketches**. The copies inside the vault still have no pictures, on purpose. The outside copy is made once a day, after the daily copy, and with **Back up now**; old ones are thinned out by the same rules as the copies inside the vault.
- The section shows two lines: **Kept** ("on this Mac" or "in the folder “Dropbox”") and **Last made** (the date and time, "Being made now…" while the first one is being made, or "Not yet"). A second copy that has never been made is made as soon as the vault is open, in the background, whatever else was done that day.
- If the folder you chose cannot be reached (the disk is not connected, Dropbox is not there), the copy is kept on this device instead and the section says: "The folder you chose could not be reached, so this copy was kept on this Mac. Choose the folder again." The backups inside the vault are made as always. There is no restore from the outside copy inside the app yet; you take notes back from it by hand.

**5. Reminders lists are known by their own identity, and a list of yours is never taken over without asking.**
- Once a note and its Reminders list are linked, PARAGON remembers the list by its own identity, not only by its name. If there are two lists with the same name, PARAGON uses the one it is linked to and leaves the other alone, and the sync report says so: There are two Reminders lists called "Trip". PARAGON uses the one it is linked to and leaves the other alone.
- When a new note has the same name as a Reminders list that holds reminders PARAGON did not make (say your own list "Trip"), the sync stops and asks first, with the alert you know from build 307, **Sync stopped to ask you**, and the buttons **Do it** and **Cancel**. It says: "Reminders already has a list called “Trip” with 3 reminders that PARAGON did not make. This sync would join it to the note “Trip” and add those reminders to the note as tasks. To keep them apart, cancel and rename the note or the list. Nothing was changed."
- **Cancel** changes nothing, in the note and in your list. **Do it** joins them, and the sync report says: The note "Trip" was joined to the Reminders list "Trip", which was already there. You are not asked for an empty list, for the Inbox and daily lists, for a list you named in the note's `reminders-list:` line, or for a list that is already linked.

**6. Choosing a folder looks first.**
- When you choose a vault folder, PARAGON now looks inside before it does anything, and a sheet tells you what it found. While it looks: "Looking at this folder…" and "Nothing is written."
- A folder that is already a vault: "This folder has 1,412 notes." and "It is a PARAGON vault.", with the button **Open it**.
- A folder that is not a vault: "This folder is not a PARAGON vault.", then "It has 12 notes of its own. They stay as they are." (when it has notes) and "Setting it up adds the PARAGON folders, an Inbox note and templates.", with the button **Set it up here**. Nothing is written into the folder before you press it.
- If iCloud is still listing the folder: "iCloud is still listing this folder." and "PARAGON is waiting and has written nothing. This can take a minute." A folder that is only still arriving is not called empty; when an iCloud folder may not be fully listed yet, a caution line says so. A folder that cannot be read: "PARAGON cannot read this folder." and "Nothing was written. Choose another folder."
- **Cancel** (Escape on the Mac) leaves everything as it was. Starting the app and **Open … again** still open your folder directly, without the sheet.

**7. Re-reading the vault no longer stops the app.**
- PARAGON checks the vault every 10 seconds, when it comes to the front and when iCloud reports a change, to pick up changes from your other device. Before, it read every note again each time, and the screen waited for it.
- Now it reads only the notes that changed, and does it in the background. You can keep typing and scrolling.
- What you will notice: with many notes, no more short freezes.

**8. Task counts in the sidebar are worked out once.**
- The numbers beside your notes in the sidebar were counted again every time the sidebar was drawn. Now each count is worked out once when its note changes, and kept.
- What you will notice: scrolling the sidebar stays smooth in a big vault. The numbers are the same as before.

**9. Very long titles, and renames that only change capitals.**
- A note with a very long title now gets a shortened file name behind the scenes (at most 180 bytes). The full title is kept in the note's `title:` line and shown everywhere in PARAGON, and links to the note work by that title. If two shortened names would be the same, the later ones get " 2", " 3".
- A rename that only changes capitals, such as "website relaunch" to "Website Relaunch", now works. Before, it was refused because "the name is already in use" (by the note itself).

**10. The sync has its own access to the vault.**
- The Reminders sync and the screen used to share one access to your notes folder. Now the sync has its own copy of it, so a sync in the background and your typing cannot trip over each other.
- Nothing to see; it removes a source of rare, odd errors.

**11. Very large notes stay quick to type in.**
- While you type, only the lines you changed are restyled (bold, headings, links, tick boxes). The whole note is restyled 0.4 seconds after your last key.
- What you will notice: a note of several thousand lines no longer lags behind your fingers. A short note behaves as before.

**What did not change.** The backups inside the vault and their tiers, **Restore a copy**, the brake for mass changes, syncing in both directions, the note version winning when both sides changed the same task, and the names and places of your notes.

**The version.** It shows as "PARAGON 1.0 (308)".

## Build 307 · 12 November 2026

**Safety first: eight changes so that PARAGON never loses your notes, tasks or settings by accident.** This is round 1 of the premium review.

**Before (build 306).**
- The check that runs before each upload started a test copy of PARAGON on the Mac that shared its storage with your real app. It erased your Mac settings (about 45 of them).
- Restoring the oldest backup deleted that backup first, and the app still said "Restored 0 files".
- Renaming a list in Reminders made the next sync cancel all the tasks of that note.
- One sync could cancel or delete any number of tasks and reminders without asking.
- Only the 10 newest backups were kept, so ten backups could cover only a few hours.
- The copy before each sync froze the app while it was made.
- A device that lost its sync memory undid ticks and edits you had made in Reminders.
- Deleting a note left its open reminders in Reminders, and every sync added a warning line for each one.

**1. Your Mac settings are no longer erased by the upload check.**
- The test copy of PARAGON that runs before each upload now has its own name and its own storage. It can no longer touch the app you installed.
- As a second safety, test mode refuses to start on a Mac where a real notes folder is remembered. It then does not erase anything and does not open anything.
- What you will notice: after a release, your folder, automatic sync, calendar choices and a running focus clock are still there.

**2. Restoring a backup never deletes that backup.**
- When you press **Restore a copy** (Settings › Backups), PARAGON first saves what you have now. Before, this could push the backup you wanted out of the list and delete it.
- Now old backups are cleared only after the restore is finished.
- If nothing was put back, the app says so plainly. It no longer says "Restored 0 files" as if it had worked.

**3. Renaming a list in Reminders no longer cancels its tasks.**
- Before, a new empty list with the old name was made, and every open task of the note was marked cancelled.
- Now, when a task's reminder is not in its list, PARAGON looks for it in all your Reminders lists, by its own identity and by its PARAGON mark. If it finds the reminder in the new list, it follows it. The task is not cancelled.

**4. A brake for mass changes.**
- If one sync would cancel or delete more than 5 tasks or reminders, it stops before it changes anything.
- The same happens when it would cancel or delete more than a third of one list that has 3 or more tasks.
- A message shows what the sync would do, with two buttons: **Do it** and **Cancel**. **Cancel** changes nothing.
- The message is titled **Sync stopped to ask you**. The timed automatic sync shows a short line instead ("Sync stopped: it would change 8 tasks. Press Sync now to look.") and waits.
- The timed automatic sync never does a mass change. It waits until you press **Sync now** and agree.
- A list that fails to load (Apple's side is busy or the account is still loading) is never read as "everything was deleted".

**5. Backups are kept in tiers.**
- The last 5 copies made before a sync.
- One copy per day for 14 days.
- Every other copy from today and yesterday (the copy before a restore, before a rename, and your own **Back up now** copies), so the way back is never pushed out the same day.
- One copy per week for 2 months.
- Copies made by **Back up now** and before a restore count as daily or weekly, by their date.
- Before, only the 10 newest were kept, and the daily ones were pushed out the same day.

**6. The copy before a sync no longer freezes the app.**
- The copy before a sync and the copy made by **Back up now** are made in the background. You can keep typing. The sync starts when the copy is done.
- Not changed yet: the copy before a rename is still made the old way. A rename is rare, and it must not start before its copy is finished.

**7. The device identity is kept safely, and a missing sync memory is handled with care.**
- Each device now keeps its identity in a second safe place and reuses it.
- If a device's sync memory is missing, the first sync takes over the ticks and edits from Reminders. Before, it undid them (ticked reminders were un-ticked and renamed ones were changed back).
- If the memory file exists but cannot be read, the sync stops and shows a message. It no longer starts again from zero. Try again in a moment.

**8. Deleting a note asks about its reminders.**
- When you delete a note, PARAGON asks once: remove its open reminders from Reminders too, or keep them. The buttons are **Remove reminders** and **Keep reminders**. A note with no open reminders asks nothing.
- Either way, the repeating warning lines ("missing or unreadable") stop.
- If you press **Put back** in **Deleted**, the note and its reminders are linked again.

**What did not change.** Syncing in both directions, the note version winning when both sides changed the same task, the daily copy, **Show in Finder**, and the 30 days that deleted notes are kept.

**The version.** It shows as "PARAGON 1.0 (307)".

## Build 306 · 12 November 2026

**Swipe an Inbox line to tomorrow, and Undo after any swipe to tomorrow.**

**Before (build 305).** Task rows could be swiped to tomorrow, but Inbox lines could not: they had only the Tomorrow button after you picked a line. After a swipe to tomorrow the message "Moved to tomorrow." had no way back; to undo it you had to open the task and set the old date by hand.

**New, swipe an Inbox line to tomorrow.**
- In the Inbox, swipe a line from the right edge to the left to move it to tomorrow. A full swipe does it at once.
- The button says **Tomorrow**, with the hand-drawn sunrise mark, in the evening colour, the same as on task rows since build 305.
- The line keeps its time of day (a call at 14:00 becomes a call at 14:00 tomorrow).
- Only open lines offer it. Ticked and cancelled lines do not.

**New, Undo after a swipe to tomorrow.**
- Both swipes (task rows in every list, and Inbox lines) now show "Moved to tomorrow." in the banner at the bottom with an **Undo** button. It is the same **Undo** that the buttons over **Overdue** on Today have had since build 277, and it stays about eight seconds.
- **Undo** gives the task its old date back, or no date if it had none. The time of day is never changed by the move, so **Undo** does not touch it either.
- **Undo** only writes back if the task still has the date the swipe gave it. If you or another device changed the date in the meantime, the task is left as it is (the same rule as the Overdue undo).

**What did not change.** Swipe from the left edge to tick, the **Tomorrow** button under a picked Inbox line, the Mac right-click date options, and the buttons over Overdue.

**The version.** It shows as "PARAGON 1.0 (306)".

## Build 305 · 12 November 2026

**Swipe a task to tomorrow, and a check that the apps really open before every upload.**

**Before (build 304).** Moving a task to tomorrow meant opening the task or using the date options. Swiping a task from the left edge ticked it, but the other edge did nothing. Builds 301 to 303 hung at start (the iPhone app crashed at launch, the Mac app froze with no window) and nothing noticed it before the upload.

**New, swipe a task to tomorrow.**
- In any task list on the iPhone and iPad, swipe a task from the right edge to the left to move it to tomorrow. A full swipe moves it at once.
- The task keeps its time of day (a call at 14:00 becomes a call at 14:00 tomorrow) and its repeat rule.
- A message "Moved to tomorrow." appears.
- Finished and cancelled tasks do not offer it.
- Swiping from the left edge still ticks a task done (since build 304).
- On the Mac the right-click menu's date options are unchanged.

**New, behind the scenes: a launch check before every upload.**
- Before each upload to TestFlight, the iPhone app (in the simulator) and the Mac app are started with a test vault and watched for 20 seconds. If either one is still busy (the processor working hard) or has stopped, the upload is stopped.
- A screen test does the same kind of check on the test runs: it opens the app, waits for the Today screen and checks the app is still running 10 seconds later.
- Why: builds 301 to 303 hung at start and nothing noticed.
- You do not see this in the app. It only makes a hanging build much less likely to reach you.

**What did not change.** Swipe to tick, the Mac right-click date options, what the date of a task means, and everything else in the lists.

**The version.** It shows as "PARAGON 1.0 (305)".

## Build 304 · 12 November 2026

**The Mac app opens again, swipe a task to tick it, today's count in the menu bar, and a tidier Today band.**

**Before (build 303).** The Mac app would not open: it froze at start, one processor at 100 % and the memory climbing. The new sync ring in the menu bar kept redrawing itself without pause. Ticking a task meant tapping its circle. The menu bar ring showed only the sync word. On **Today**, the "Create today's note" / "Today's note" button was a worded button on its own second row in the purple band.

**Fixed, the Mac app opens again.**
- The ring in the menu bar is now drawn once per minute, and its pictures are kept for reuse, so nothing redraws without pause. The app opens normally and the processor stays calm.
- Fixed: the iPhone app could hang at launch since build 301, and iOS then closed it — it looked like a crash, and sometimes it got through. The sync ring at the top right kept re-measuring itself without end. It is now laid out in one steady way, and the app opens straight away.
- Fixed: the filter chips in All actions are measured once instead of trying two layouts over and over (the same kind of trap).

**New, swipe a task to tick it.**
- In any list, swipe a task from the left edge to tick it done. A full swipe ticks it at once.
- On the iPhone and iPad it gives the same gentle tap as tapping the circle.
- On a task that is already ticked, the same swipe says **Not done** and opens it again.
- Cancelled tasks have no swipe.
- It works in the lists (Today, All actions, Search, Inbox and the others), and on the Mac with two fingers on the trackpad.

**New, today's count beside the menu bar ring.**
- The Mac menu bar sync ring now shows the number of tasks due today right beside it, for example "3 · 11:20".
- Nothing is shown when no task is due today. Over 99 it shows "99+".

**Changed, Today's purple band.**
- The "Create today's note" / "Today's note" button was a worded button on its own second row. It is now a small round calendar button, the same size as **Start the day** and **Close the day**, in one row with them beside the date.
- The band is one row shorter, so the lists start higher on the screen.

**What did not change.** The sync itself, the menu and the settings switch of the menu bar item, what ticking does to a task, and what the buttons on the band do.

**The version.** It shows as "PARAGON 1.0 (304)".

## Build 303 · 12 November 2026

**The sync ring in the Mac menu bar, and a tap you can feel when you tick a task.**

**Before (build 302).** The sync ring lived only at the foot of the Mac sidebar and on the iPhone's sync button, so you had to open the PARAGON window to see how fresh the last sync was. Ticking a task done on the iPhone or iPad made no feel at all.

**Now, the Mac menu bar has a second PARAGON item.**
- Beside the quick-capture item there is a clock ring (16 points) with the short word next to it ("10:55", "Yesterday", "Syncing…"). It follows the same rules as the sidebar ring: green for the first hour, yellow after that or while a sync waits for iCloud, a full red ring after conflicts, grey and empty before any sync. It empties over two hours and redraws every minute.
- Clicking it opens a menu: the sync line (for example "Synced at 10:55"), **Sync now**, **Show me what would change…**, **Last sync report…**, **Sync settings…** and **Show PARAGON**.
- **Settings › Reminders sync** has a new switch, **Show the sync ring in the menu bar**. It is on by default; switch it off and the item is gone.

**Now, iPhone and iPad give a soft tap when you tick a task done.**
- You feel it in any list, and on a box in a note.
- Unticking a task gives nothing. The Mac gives nothing.

**What did not change.** The sync itself, the sidebar ring, the quick-capture item and what ticking does to a task.

**The version.** It shows as "PARAGON 1.0 (303)".

## Build 302 · 12 November 2026

**Search has the same neat filter chips as All actions.**

**Before (build 301).** The filter boxes on All actions were small rounded chips, but **Search** still had its old boxes: on the Mac Apple's own tick boxes, on the phone a row of chips with big coloured headings.

**Now, the Search boxes are chips on the Mac, the iPad and the iPhone.**
- The four groups (**Tasks**, **Kind of note**, **How the note stands**, **Tags**) are the same premium chips as on All actions.
- A chip that is off has a soft grey fill. A chip that is ticked is filled in its group's own colour, with white words and a small tick.
- The group names are small grey capitals instead of big coloured headings.
- On the Mac they were Apple's own tick boxes before; now they are chips, like on the phone.
- The space between chips is 5 points everywhere.

**What did not change.** What the boxes search for, the results, the saved searches and the other screens.

**The version.** It shows as "PARAGON 1.0 (302)".

## Build 301 · 12 November 2026

**The same sync ring on all three devices, a tap you can feel, "New Entry", and a smaller filter.**

**Before (build 300).** Only the iPhone had the clock ring on its sync button. On the Mac and the iPad a small pill at the foot of the sidebar said "Synced at 10:55". The + button's screen was called "New note" and the filter boxes on All actions took a lot of room.

**Now, the Mac and iPad sidebar has the ring too.**
- The pill that said "Synced at 10:55" is gone. In its place, at the foot of the sidebar, is the same clock ring the iPhone got in build 300: a small ring (22 points) round the hand-drawn sync mark.
- The ring is full just after a sync and empties over two hours. It is green for the first hour and yellow after that, and also yellow while a sync waits for notes from iCloud. It is a full red ring when the last sync had conflicts, and grey and empty before any sync.
- Next to it is a short word: the time ("10:55"), "Yesterday", the day ("9 Nov"), "Syncing", "iCloud", "Not yet", or "2 conflicts".
- Press it to sync now. Right-click (press and hold on the iPad) for the menu: **Sync now**, **Show me what would change…**, **Last sync report…** and **Sync settings…**.
- The Mac, the iPad and the iPhone now look and work the same.

**Now, on the iPhone, you feel it when a sync is done.** When a sync finishes you get a soft tap if all is well, and a warning buzz if it ended with conflicts.

**Now, "New note" is called "New Entry".** The screen the + button opens (Aspiration, Goal, Project, Area, Resource, Capture) is called **New Entry**: its title, the + button's name and tip, and the **New Entry…** button on an empty right-hand column. In the Inbox, **New note from this line…** keeps its name, because it really makes a note.

**Now, the All actions filter is smaller and neater.**
- The row names are small grey capitals (**WHEN**, **MARK**, **TAGS**) instead of big green headings.
- Each choice is a rounded chip. Off: a soft grey fill. Ticked: filled in the screen's colour with white words and a small tick. The same on the Mac and the iPhone.
- The empty gap under the boxes is gone. Before, the box area was always 260 points tall; now it is only as tall as its boxes, so more of your list shows.
- **Search** kept its Mac tick boxes in this build; build 302 gave it the chips too.

**What did not change.** What the sync does, the lists, your notes and the other screens.

**The version.** It shows as "PARAGON 1.0 (301)".

## Build 300 · 12 November 2026

**The sync button shows the sync.**

**Before (build 299).** On the iPhone a green pill under the Today title said "Synced at 10:05". Pressing it opened Settings. The sync button at the top right only started a sync and showed nothing about the last one.

**Now, on the iPhone, the pill is gone.** The sync button at the top right of every iPhone screen (Today, Inbox and the others) has a clock ring round it:
- Just after a sync the ring is full. It empties over two hours, like a clock running down.
- It is green for the first hour and yellow after that. It is also yellow while a sync waits for notes to arrive from iCloud.
- It is a full red ring when the last sync had conflicts.
- It is a grey, empty ring when there has never been a sync.
- While syncing, the button turns and the ring is full.

**Now, a small word under the button** says what happened: the time of the last sync today ("10:05"), "Yesterday", the day ("9 Nov"), "Syncing", "iCloud" (waiting for iCloud), "Not yet", or "2 conflicts".

**Now, press and long press.**
- Press the button: sync now, as before.
- Press and hold: a menu with **Sync now**, **Show me what would change…**, **Last sync report…** and **Sync settings…**. **Sync settings…** opens Settings at the Reminders sync part; this is what pressing the pill used to do.

**What did not change.** The Mac and the iPad are as in build 299: the sync pill stays at the foot of the sidebar. Nothing else changed.

**The version.** It shows as "PARAGON 1.0 (300)".

## Build 299 · 12 November 2026

**One New note button, and notes in the Inbox.**

**Before (build 298).** On the Mac and the iPad window there were two buttons at the top right that opened the same capture screen: the tray (Quick capture) and the coloured **+ New note**. **New note** always started on Project when you were in Inbox, Calendar or Search. A capture saved as **A note** into the Inbox was written into the Inbox note, but the Inbox screen listed only tasks, so you could not see these notes there.

**Now, one button (Mac and iPad window).**
- The separate **Quick capture** button (the tray) at the top right of the window is gone.
- The coloured **+ New note** button does everything: its window has **Capture** as one of its six choices.
- The keyboard shortcuts stay: **⌘N** New note, **⇧⌘N** Quick capture.
- The menu bar capture and the iPhone are unchanged (the iPhone already had just one **+** button).

**Now, New note remembers your last choice.**
- In a section with its own kind (Projects, Areas, Resources, Goals, Aspirations) it still starts on that kind.
- On Today it starts on **Capture**.
- Everywhere else (Inbox, Calendar, Search and so on) it starts on the choice you used last time, instead of always Project.

**Now, captured notes show in the Inbox.**
- A capture saved as **A note** into the Inbox is written into the Inbox note under a **Notes** heading.
- The Inbox screen has a **Notes** part under the tasks, with one row for each captured note.
- Each row has **Make task**: it becomes a task in the list above, to sort like any other.
- Each row also has a bin button to delete the note.
- The Inbox shows **Inbox zero** only when there are no tasks and no notes.

**What did not change.** Tasks in the Inbox, Quick capture itself, the menu bar capture, the files in your vault and all the colours are as in build 298.

**The version.** It shows as "PARAGON 1.0 (299)".

## Build 298 · 12 November 2026

**Find the words on a picture, turn them into tasks.**

**Before (build 297).** After you searched for words, a picture opened big looked the same as always, so you had to look for the words on it yourself. A photo of a handwritten list could only be copied or shown as text, not turned into tasks.

**Now, the words are marked on the picture (iPhone, iPad and Mac).**
- Search for some words, then open a picture big (tap it in a note, or in the Pictures gallery).
- The places on the picture where those words are get soft tinted boxes.
- The boxes stay on the words while you pinch to zoom and move the picture around.
- No search means no boxes.

**Now, Make tasks (iPhone, iPad and Mac).**
- A new choice, **Make tasks**, in a picture's menu: press and hold the picture (iPhone and iPad) or right-click it (Mac). It sits next to **Caption...**, **Copy words** and **Show words**.
- It reads the words in the picture and writes each line as an open task (a line starting with "- [ ]") straight under the picture in the note.
- Handy for a photo of a handwritten list or a whiteboard.
- If the picture has no words, it says **No words found in this picture**, and nothing is written.

**What did not change.** Search pictures, Select part, Copy words, Show words, zoom, captions, paste, sorting the gallery, the files in your vault and all the colours are as in build 297.

**The version.** It shows as "PARAGON 1.0 (298)".

## Build 297 · 12 November 2026

**Find a picture, copy part of it.**

**Before (build 296).** The Pictures gallery of a note always showed every picture, so in a note with many pictures you had to look through all of them to find one. Copy words always copied all the words of a picture, even when you wanted only one line of a receipt.

**Now, Search pictures (iPhone, iPad and Mac).**
- The **Pictures** panel of a note (shown when a note has two or more pictures) has a small **Search pictures** box.
- Type, and only the pictures whose words contain everything you typed are shown. Capital letters do not matter.
- Clear the box and all the pictures are shown again.
- If no picture matches, it says **No picture has these words**.

**Now, Select part (iPhone, iPad and Mac).**
- A picture opened big has a **Select part** button at the bottom.
- Press it, then drag a box over just the words you want. When you let go, only the words inside the box are read and copied, and a short note says **Words copied**. If there are no words in the box, it says **No words in that part**.
- Zoom goes back to normal size while you select.
- Press the button again (it now reads **Stop selecting**) to leave without copying.
- It works for photos and pasted pictures. On the iPhone and iPad, a sketch opens for drawing, so there the words of a sketch are copied with the **Copy words** button only.

**What did not change.** Copy words (all the words), Show words, zoom, captions, paste, sorting the gallery, the files in your vault and all the colours are as in build 296.

**The version.** It shows as "PARAGON 1.0 (297)".

## Build 296 · 12 November 2026

**Words under pictures, and sketches in search.**

**Before (build 295).** You could copy the words PARAGON read in a picture, but not see them in the note. A search result from a sketch said "In a picture: ...", as if it were a photo. After you drew on a sketch again, its new words were read only once the note's text changed, so search could stay behind. And on the iPhone and iPad, a sketch opened to draw on had no Copy words button; only photos and pasted pictures had it.

**Now, Show words (iPhone, iPad and Mac).**
- Press and hold a picture in a note (right-click on the Mac) and choose **Show words**. It sits in the same menu as **Caption...** and **Copy words**.
- The words PARAGON read in the picture are written into the note right under the picture, as a quote: each line starts with ">". So you can read them, edit them and search them like normal text.
- If the words have not been read yet, PARAGON reads the picture right then.
- A picture with no words says **No words found in this picture**, and nothing is written.

**Now, sketches in search (iPhone, iPad and Mac).**
- Handwriting in sketches was already read and searched since build 294. A search result from a sketch now says "In a sketch: ..." instead of "In a picture: ...".
- Fixed: after you draw on a sketch again, its new words are read straight away. Before, they were read only once the note's text changed.
- On the iPhone and iPad, a sketch opened to draw on now has a **Copy words** button at the top too, as photos and pasted pictures have.

**What did not change.** Copy words, zoom, captions, paste, sorting the gallery, the files in your vault and all the colours are as in build 295.

**The version.** It shows as "PARAGON 1.0 (296)".

## Build 295 · 11 November 2026

**Pictures: copy their words, pinch to zoom.**

**Before (build 294).** Search could find words inside a picture, but you could not get those words out: you had to read them off the picture and type them again. A picture opened big could not be zoomed, so small print in a photographed receipt stayed small. And when a search with task boxes ticked found nothing, the hint "The words are in N notes..." counted only the notes whose text held the words, so it could say nothing at all when the words were only inside a picture.

**Now, Copy words (iPhone, iPad and Mac).**
- **Copy words** puts the words PARAGON read in a picture on the clipboard, so you can paste them anywhere.
- Three places: (1) the picture opened big has a **Copy words** button at the top; (2) in a note's text, press and hold a picture (iPhone and iPad) or right-click it (Mac) and choose **Copy words**, next to **Caption...**; (3) in the **Pictures** gallery, press and hold (iPhone and iPad) or right-click (Mac) a thumbnail.
- If the words have not been read yet, PARAGON reads the picture right then, so it works at once, also for a picture just added.
- A picture with no words says **No words found in this picture**, and nothing is copied.
- A short note, **Words copied**, tells you it worked.
- The words are read on the device with Apple's text recognition; nothing leaves your iPhone, iPad or Mac.

**Now, pinch to zoom (iPhone, iPad and Mac).**
- On a picture opened big, pinch with two fingers to zoom in, up to 5 times. On the Mac, pinch on the trackpad.
- While zoomed, drag the picture to move around in it.
- Double-tap to go back to normal size. When the picture is at normal size, a double-tap zooms in to 2.5 times.
- **Done** (Escape on the Mac) closes the picture as before.

**Now, the search hint counts pictures too.** When a search with task boxes ticked finds nothing, the hint "The words are in N notes..." now counts the notes found by the words inside their pictures as well as the notes whose text holds the words. A search whose words are only in a picture no longer gets a hint that says nothing.

**What did not change.** Search results, the "In a picture: ..." line, captions, paste, sorting the gallery, the files in your vault and all the colours are as in build 294. Copy words changes no file: neither the note nor the picture.

**The version.** It shows as "PARAGON 1.0 (295)".

## Build 294 · 11 November 2026

**Paste on the iPhone, search inside pictures, and sorting the gallery.**

**Before (build 293).** A copied picture could be pasted only on the Mac. Search found the words in your notes, but not the words written inside a picture (a photographed receipt, a screenshot, a whiteboard). The thumbnails in the Pictures row stayed in the order of the text, and the only way to change that was to cut and paste the picture lines yourself.

**Now, pasting a picture (iPhone and iPad).**
- Copy a picture, press and hold in a note's text and choose **Paste**. On an iPad with a keyboard, Command-V works too.
- The picture is saved as a JPEG in the **Pictures** folder of your notes folder, named "Pasted 2026-11-11 154207.jpg" (the date and time of the paste). If that name is taken, a number is added. Its longest side is at most 2048 points, so a big photo does not fill your vault.
- Its picture line goes where the cursor is, and the picture shows at once.
- When the clipboard holds text, the text is pasted as text, as before.
- The Mac (build 293) still saves PNG.

**Now, search finds words inside pictures (iPhone, iPad and Mac).**
- PARAGON reads the text in every picture a note shows. It uses Apple's own text recognition on the device; nothing leaves your iPhone, iPad or Mac.
- It reads in the background, a few pictures at a time, so nothing slows down. What it has read is remembered, in the app's own storage and not in your notes folder, and a picture is read again only when its file changes.
- A note whose pictures hold all the words you search for is found. Its result shows a line "In a picture: ..." with the words around the match.
- A picture that is still on its way from iCloud is read once it has arrived.

**Now, the gallery can be sorted (iPhone, iPad and Mac).**
- Drag a thumbnail onto another to change the order. On the Mac, drag with the mouse; on the iPhone and iPad, press, hold and drag.
- The pictures move in the note's text too: each picture takes the place of another, and the text around them stays exactly where it was.

**What did not change.** Captions, drag from Finder, sketches, photos, paste on the Mac, the files in your vault and all the colours are as in build 293.

**The version.** It shows as "PARAGON 1.0 (294)".

## Build 293 · 11 November 2026

**Paste pictures, and a gallery.** On the Mac a copied picture pastes straight into a note, and a note with several pictures shows them all in a small row on top.

**Before (build 292).** You could add a picture to a note by dragging a file from Finder (build 290), by drawing a sketch or by taking a photo. A screenshot, or a picture copied from Safari, Preview or Photos, could not be pasted: you had to save it as a file first. A note with many pictures showed them only one after the other in the text, so you scrolled to find one.

**Now, pasting a picture (Mac).**
- Copy a picture (a screenshot, or an image copied from Safari, Preview or Photos), put the cursor in a note's text and press Command-V (or choose **Edit › Paste**).
- The picture is saved as a PNG in the **Pictures** folder of your notes folder, named "Pasted 2026-11-11 15.42.07.png" (the date and time of the paste). If that name is taken, a number is added.
- Its picture line goes where the cursor is, and the picture shows at once in the text, like the other pictures.
- Picture files copied in Finder and pasted are copied into **Pictures** too, like dragging them from Finder in build 290. The original stays where it was.
- When the clipboard holds text, the text is pasted as text. Text wins.

**Now, the Pictures gallery (iPhone, iPad and Mac).**
- A note with two or more pictures shows a **Pictures** row above its text.
- It holds a small square thumbnail (about 64 points) of every picture in the note, in the order they appear in the text. The number of pictures shows beside the heading.
- The row can be folded away by pressing its heading. The app remembers it.
- A press on a thumbnail opens that picture big, as a press on the picture in the text does.
- A note with one picture, or none, shows no gallery.

**What did not change.** Captions, drag from Finder, sketches, photos, the files in your vault and all the colours are as in build 292.

**The version.** It shows as "PARAGON 1.0 (293)".

## Build 292 · 11 November 2026

**A quiet sync pill.** The sync button is gone from the toolbar; the sidebar foot shows a small pill instead.

**Before (build 291).** The toolbar on the Mac and iPad had a circling-arrows sync button, with a menu: **Sync now**, **Show me what would change…**, **Last sync report…**. The foot of the sidebar had a grey line, "Synced at 15:05"; pressing it opened Settings.

**Now, the toolbar.** The sync button is gone, at your request. The sync runs by itself every few minutes, as before.

**Now, the pill at the foot of the sidebar.**
- It is a small pill: a coloured dot and the words, for example "Synced at 15:05". Green is all fine, orange is something to look at, purple is syncing or waiting, with a small turning wheel while a sync runs.
- One press syncs now.
- Right-click (press and hold on the iPad) opens **Sync now**, **Show me what would change…**, **Last sync report…** and **Sync settings…**.
- Hold the pointer over it for a tip: "... all fine", or "N things worth knowing, nothing to do".
- **File › Sync with Reminders** (⇧⌘R) still works.

**Now, the iPhone.** The pill sits at the top of Today and still opens Settings. The iPhone's own sync button stays.

**What did not change.** Tasks, notes, the files, the sync itself and all the colours are as in build 291.

**The version.** It shows as "PARAGON 1.0 (292)".

## Build 291 · 11 November 2026

**Calmer screens.** Fewer words, fewer loose numbers, and long lists you can fold away.

**Before (build 290).** In the Inbox, the long list of places a line can go was always open, so you scrolled a lot. **Today** had a big "0 due today" number in the purple band, and a "Today's note" heading with an **Open** button under the events. Its lists could not be folded, except **Calendar**. Counts beside headings (for example "Calendar 1", "Projects 7") were loose grey numbers. An empty page had an icon, a title and a sentence explaining it. A calendar event had a bare "open in Calendar" mark. The sync button's hover tip said, for example, "Last sync: 8 warnings".

**Now, Inbox.**
- Under **Where things go**, the **Projects** and **Areas** groups each fold away with a chevron by their heading. The app remembers which ones you folded.
- The grey box "Pick a line on the left..." is gone. It only shows once a line is picked.

**Now, Today.**
- The big "0 due today" number is gone from the purple band. The **Due today** list below already says it.
- The band now carries a white **Today's note** button, with a calendar mark and the words. When there is no note for today, it says **Create today's note**. The old "Today's note" heading with its **Open** button is gone.
- Tasks written in today's note still show, under **From today's note**, but only when there are some.
- **Next actions**, **Overdue** and **Due today** fold away like **Calendar** does, and the app remembers which are folded.

**Now, counts.** The numbers beside headings everywhere (for example "Calendar 1", "Projects 7") are small capsules in the heading's colour, not loose grey numbers.

**Now, empty pages.**
- The sentence that explained the page is gone. The icon now sits in a soft circle of the part's colour, above the title.
- **No note open** shows only that icon and the **New note...** button.
- Warnings keep their sentence, for example "Still coming from iCloud".

**Now, Calendar rows.** The "open in Calendar" mark is a small round button, tinted in the colour of the event's calendar.

**Now, the toolbar's hover tips.**
- The coloured **+** is **New note** in this section (⌘N).
- The tray is **Quick capture**, a thought into the Inbox (⇧⌘N).
- The circling arrows sync your tasks with Apple Reminders now (⇧⌘R). It also runs by itself every few minutes (set in Settings).
- The sync tip now says "Synced with Reminders at 15:05 - all fine". When there were notes, it says "... N things worth knowing, nothing to do (see Last sync report...)" instead of "Last sync: 8 warnings". The word "warnings" became "worth knowing".

**What did not change.** Tasks, notes, the files, the sync itself and all the colours are as in build 290.

**The version.** It shows as "PARAGON 1.0 (291)".

## Build 290 · 11 November 2026

**Captions, pictures from Finder, and a tidier note header.**

**Before (build 289).** A picture had no words under it. On the Mac you could not drag a picture file into a note. A note without tasks said its kind twice: "Daily note" in the coloured band and again as the heading of the panel under it. In the panel, each fact (for example **List**, **In area**, **Serves**) had its small grey label over its value, so it did not line up with the buttons beside it.

**Now, captions under pictures.**
- The alt text of a picture, the words in `![My caption](...)`, shows as a small grey line under the picture. iPhone, iPad and Mac.
- The words "Sketch", "Photo" and "Picture", and empty alt text, show no caption.
- Mac: right-click (or Control-click) a picture and choose **Caption...**. iPhone and iPad: press and hold a picture and choose **Caption...**.
- A small window opens with a text field, **Cancel** and **Save**.
- **Save** writes the words as the alt text, so Obsidian and other markdown apps show the same caption. Clearing the field removes the caption.

**Now, pictures from Finder (Mac).**
- Drag picture files (png, jpg, jpeg, heic, gif) from Finder into a note.
- Each is copied into a new **Pictures** folder in your notes folder, with the same file name, or "name 2.jpg" if that name is taken.
- Its line goes where you dropped it, and the picture shows at once.
- The original file stays where it was.

**Now, the note header.**
- The coloured band no longer repeats the kind of note. A daily note says how far the day is from today: "Today", "Yesterday", "Tomorrow", "3 days ago" or "In 3 days". Any other note without tasks says "No tasks yet".
- Facts in the panel (for example **List**, **In area**, **Serves**) now sit on one line: the small grey label, then the value. They line up with the buttons beside them (**Tags...**, **Status**), and the panel is lower.

**What did not change.** Pictures in the text, photos, sketches, tasks, the file format and the sync are as in build 289.

**The version.** It shows as "PARAGON 1.0 (290)".

## Build 289 · 11 November 2026

**Pictures in the text, and photos.** A picture in a note now shows right where you wrote it. And you can put a photo into a note.

**Before (build 288).** A sketch showed in the text as a line of link text, like `![Sketch](../Sketches/...)`. The picture was only in a row called **Sketches** under the note. There was no way to add a photo.

**Now, pictures in the text.**
- Every picture link to a file in your vault shows as the picture itself, right where the line is, while you write. This is for `.png`, `.jpg`, `.jpeg`, `.heic` and `.gif` files: sketches, photos, and pictures you added in Obsidian.
- It works on the iPhone, iPad and Mac.
- You do not see the link text any more. The file on disk still holds the normal markdown link, so Obsidian and other apps show the picture too.
- The picture is as wide as the text, at most, and at most 320 points tall, with rounded corners.
- A picture that iCloud has not sent yet shows a small grey box: **On its way from iCloud**.

**Now, pressing a picture.**
- A sketch on the iPhone or iPad opens the drawing page, so you can draw on it again. **Done** saves over it.
- A photo, or any picture on the Mac, opens bigger. Press **Done** to close it. On the Mac, Escape closes it.

**Now, removing a picture.**
- Put the cursor right after the picture and press Backspace (Delete on the Mac). The picture and its link go from the note.
- The picture file stays in its folder.

**Now, the Sketches row is gone.** The pictures are in the text now, so the row under the note is not needed.

**Now, photos (iPhone and iPad).**
- There is a new photo button in the bar above the keyboard, beside the pencil.
- It offers **Take photo** (the camera) and **Choose photo** (your photo library).
- The first time you take a photo, the phone asks once if PARAGON may use the camera. Choosing a photo needs no permission.
- The photo is saved as a JPEG (longest side 2048 pixels) in the vault's **Photos** folder, for example `Photo 2026-11-11 123005.jpg`.
- A line like `![Photo](../Photos/Photo%202026-11-11%20123005.jpg)` goes into the note where the cursor was, and the photo shows at once.

**What did not change.** Sketches are saved as in build 288. The file format, tasks, lists, bold, italic, strikethrough, headings and the sync are as before.

**The version.** It shows as "PARAGON 1.0 (289)".

## Build 288 · 11 November 2026

**Apple Pencil sketches, numbered lists and strikethrough.** The third step of "checkboxes, rich text, Apple Pencil": you can now draw in a note, numbered lists keep counting, and text can be struck through.

**Before (build 287).** The bar above the keyboard had four buttons: checkbox, B, I and H. Return carried on tasks and bullets, but not numbered lists. Text could not be struck through while you wrote. There was no way to draw in a note.

**Now, numbered lists.**
- Return on a line like `1. milk` starts `2. ` on the next line, with the same indent.
- The `1)` style works too: `1)` becomes `2)`.
- Return on an empty numbered line ends the list. The number goes and the line is empty, the same as for tasks and bullets.

**Now, strikethrough.**
- On the iPhone and iPad there is a new **S** button in the bar above the keyboard, the letter S with a line through it. It sits beside B, I and H.
- It puts `~~` around the selected text, or the word the cursor is in. Pressed again, it takes the strikethrough off.
- On the Mac, use Format, Strikethrough, or Shift-Command-X.
- While you write, the text shows struck through. The `~~` marks are hidden except on the line the cursor is on, like bold.
- The file stays plain markdown.

**Now, Apple Pencil sketches (iPhone and iPad).**
- There is a new pencil button at the end of the bar above the keyboard.
- It opens a drawing page with Apple's own tools: pen, marker, pencil, eraser, lasso, colours and ruler. Draw with Apple Pencil or with your finger.
- **Cancel** throws the sketch away. **Done** saves it.
- The sketch is saved in the vault's **Sketches** folder as a picture (PNG), for example `Sketch 2026-11-11 114005.png`. A drawing file with the same name (`.drawing`) is saved next to it, so you can draw on it again later.
- A line like `![Sketch](../Sketches/Sketch%202026-11-11%20114005.png)` is put into the note where the cursor was. So Obsidian and other markdown apps show the picture too.

**Now, the Sketches row.**
- Under the note's text, a row called **Sketches** shows each sketch the note links to as a small picture.
- Press one on the iPhone or iPad to open it and draw on it again. **Done** saves over it.
- On the Mac it opens bigger. The Mac cannot draw, because it has no Pencil.
- If you remove the link line from the note, the sketch goes from the note. The picture file stays in the Sketches folder.
- A sketch made on another device that iCloud has not sent yet shows **On its way from iCloud**.

**What did not change.** The file format, tasks, bold, italic, headings, the task menu and the sync are as in build 287.

**The version.** It shows as "PARAGON 1.0 (288)".

## Build 287 · 11 November 2026

**Rich text, and tasks that keep going.** The second step of "checkboxes, rich text, Apple Pencil" (Apple Pencil comes next): bold, italic and headings now look finished while you write, the keyboard bar gets three more buttons, a task's box has a menu, and Return carries a list on.

**Before (build 286).** Bold, italic and headings showed their effect, but the marker characters (`**`, `*`, `#`) stayed visible, only faded. The bar above the keyboard had one button, the checkbox. A task box could only be pressed to tick it. Return on a task line just started an ordinary new line.

**Now, rich text while you write.** The note file stays plain markdown. In Edit, **bold** shows bold, *italic* shows italic, and headings show big. The marker characters `**`, `*` and the `# ` of a heading are hidden on every line except the one the cursor is on. On that line they show faintly, so you can still edit them. On the iPhone and iPad, when you are not typing in the note, all markers are hidden.

**Now, the bar above the keyboard (iPhone and iPad).** Besides the checkbox button there are three new ones:
- **B** makes the selected text, or the word the cursor is in, bold. Pressed again on bold text it takes the bold off.
- **I** does the same for italic.
- With no word at the cursor, B and I put in an empty pair with the cursor between, ready to type.
- **H** steps the line: plain, big heading, middle heading, small heading, plain again.

**Now, on the Mac.** A Format menu has Bold (Command-B), Italic (Command-I) and Heading (Option-Command-H), with the same rules. There is no bar on the Mac.

**Now, a menu on a task's box.** Long-press a task's box in the note text (iPhone and iPad), or right-click it (Mac), for a small menu:
- **Cancel task**: the box becomes `[-]` and the line is struck through, like Cancel elsewhere in the app.
- **Move to tomorrow**: the due date becomes tomorrow and keeps its time of day, the same rule as Reschedule.
- Undo takes either back.

**Now, Return continues a list.**
- Return on a task line starts a new empty task below, with the same indent, like Apple Notes. Text after the cursor moves onto the new task.
- Return on an empty task line removes the box and ends the list.
- The same holds for plain bullets `- `, `* ` and `+ `: the new line gets the same bullet.
- Return with the cursor before the box works as before.

**What did not change.** The file format, the task menu elsewhere, ticking a box, the Tasks box under the note header and the sync are as in build 286.

**The version.** It shows as "PARAGON 1.0 (287)".

## Build 286 · 11 November 2026

**Tick tasks right in the note.** The first step of "checkboxes, rich text, Apple Pencil": you can now tick a task in the text of a note, and the iPhone and iPad get a bar above the keyboard.

**Before (build 285).** In a note's text (Edit) the box `[ ]` of a task was only a few characters. To tick the task you had to type an x, or tick it in the Tasks box under the note header.

**Now, ticking in the text.** Every task line in Edit has a box you can press: tap it on the iPhone and iPad, click it on the Mac.
- It works exactly like ticking the task in a task list. The box becomes `[x]` and the line gets the done date, so Reminders sync and the Done list see it.
- A repeating task gets its next copy on the line below, as it does in a list.
- Pressing a ticked or cancelled box opens the task again.
- Pressing anywhere else in the line only puts the cursor there, as before.
- The box is drawn a little bolder, in the note's colour, so it is plain that you can press it.

**Now, the bar above the keyboard (iPhone and iPad).** While you type in a note, a slim bar sits above the keyboard. For now it has one button: the checkbox. It turns the line the cursor is on into a task, or a task back into an ordinary line. Bold, italic and headings will join this bar in the rich-text build. On the Mac there is no bar: you type `- [ ] ` as before, or click the box.

**What did not change.** The Tasks box under the note header, the task menu, the file format and the sync are as in build 285.

**The version.** It shows as "PARAGON 1.0 (286)".

## Build 285 · 11 November 2026

**The sync line stays.** Two changes: the sync line is always there now, and on the Mac the Map has its own window.

**Before (build 284).** The grey sync line showed only while a sync waited for iCloud. The rest of the time you could not tell whether the last sync had worked. On the Mac the Map replaced the note you were in, in the main window.

**Now, the sync line.** The small line at the foot of the sidebar (Mac and iPad) and at the top of Today (iPhone) is always there and says where the sync stands:
- **Not synced yet** before the first sync since the app started.
- **Syncing…** while a sync runs.
- **Sync waiting for iCloud…** while it waits for notes from iCloud, as in build 284.
- **Synced at 09:12** when all went well, in grey. When the last sync was not today the day is there too: **Synced yesterday at 21:40**, or **Synced 9 Nov at 21:40**.
- **Last sync: 2 conflicts** (or **1 conflict**) in orange when the last sync reported conflicts. Warnings stay grey.

Press the line and Settings opens at **Reminders sync**: on the Mac the Settings window, on the iPad the Settings sheet, on the iPhone the Settings page, each scrolled to that part.

**Now, the Map on the Mac.** Choosing **Map** in the sidebar, or **Go › Map** (⇧⌘M), opens one big Map window. There is only ever one: choosing Map again brings it to the front. The main window stays where it was, with the note you were reading. In the Map, click a box: its links light up, and the note opens in the main window behind it, so the Map stays in front.

**What did not change.** The iPhone and the iPad keep the Map as before. The sync itself is as in build 284.

**The version.** It shows as "PARAGON 1.0 (285)".

## Build 284 · 11 November 2026

**You can see the sync waiting.** What PARAGON does has not changed. What changed is that a sync waiting for iCloud now shows itself.

**Before (build 283).** A sync that had to wait for iCloud waited invisibly. If you pressed **Sync with Reminders**, a short note passed by and was gone. A sync started by the timer waited with no sign at all.

**Now.** While a sync waits, a calm grey line "Sync waiting for iCloud…" with the sync mark shows at the foot of the sidebar on the Mac and the iPad, under the orange iCloud warning when that is there too. On the iPhone, which has no sidebar, it shows at the top of Today. It disappears the moment the sync starts by itself.

**Why grey.** Nothing is wrong: the notes are only on their way. Orange is kept for things that need you.

**What did not change.** The waiting itself, the safety rule and the other whole-vault actions are as in build 283.

**The version.** It shows as "PARAGON 1.0 (284)".

## Build 283 · 11 November 2026

**The sync waits for iCloud.** What PARAGON does with Reminders has not changed. What changed is what happens when you ask for a sync while notes are still arriving from another device.

**Before.** If you pressed **Sync with Reminders** (or the timer started a sync) while notes were still coming from iCloud from your iPad or iPhone, an alert said "Something went wrong": "3 notes are being updated from iCloud, so the sync was not started … Try again in a moment." Nothing tried again. You had to press Sync again, and the timer could put the alert up by itself.

**Now.** There is no alert. PARAGON remembers that a sync was asked for and starts it by itself the moment every note has arrived: the first re-read of the vault that finds nothing still coming and nothing being updated. Both the iCloud watcher and the 10-second check re-read the vault, so this takes seconds. If you pressed the button, a short passing note says: "Notes are still arriving from iCloud. The sync starts by itself as soon as they are here." A sync started by the timer waits quietly and says nothing.

**What did not change.** The safety rule is the same as in builds 106 and 261: a sync never runs over half a vault or over an older copy of a note. Closing the vault forgets a waiting sync. The other whole-vault actions (rename a tag everywhere, rename a note with its links, restore a backup, the sync rehearsal) still refuse with their message, as before.

**The version.** It shows as "PARAGON 1.0 (283)".

## Build 282 · 9 November 2026

**Colour at the top.** Every screen now opens with a band in its part's colour. You picked this look, A, on 9 November from the picture with three directions. It is on the Mac and the iPhone, by day and by night. What PARAGON does has not changed. Nothing under the band has moved.

**1. The band.** Before, every screen began with its title in black (white at night) on a plain background, and the part's colour showed only in small places: the headings, the dots, the panels. Now the top of every screen is a band in the part's colour: a soft gradient, from the part's colour to the same colour 80 % of the way towards the bottom right. On it are the title in white, the date or the facts in small white words (the label size, white at 85 %), and one big number, 34 points, bold, white. The 34-point number is a new text size, `Txt.bandNumber`, in the one scale. On the iPhone it is Apple's large title, bold.

**2. What the band says.**
- **Today:** "3 due today · 2 of 5 done".
- **A project, an area or a resource note:** "2 open tasks · 0 of 2 done".
- **A goal's page:** "40 %", and under it "of the way · Target 15 Aug 2027".

**3. Start the day and Close the day.** Before, they sat in Today's date row as buttons. Now they keep the same place, in the band's top row, and are drawn as white circles. They do the same as before.

**4. The sidebar's chosen row (Mac).** Before, the chosen row had Apple's blue highlight. Now it is filled in the part's colour, with white words.

**5. What did not change.** Everything under the band is as in builds 280 and 281: the tinted panels, the 17-point coloured headings, the 8-point dots, the pop-ups, the text sizes and the icons. The part colours are the same. No function has changed, and nothing moved.

**6. Documents.** How it works has a new part about the band and the parts that described a screen's top are rewritten. The look document has a new section 15, "The band", and the new size in both text-size tables.

**The version.** It shows as "PARAGON 1.0 (282)".

## Build 281 · 9 November 2026

**A calmer start, a goal that keeps its mark, and solid buttons.** Eight small things, all shipped together. What PARAGON does has not changed.

**1. The start no longer freezes.** Before, five seconds after PARAGON opened, it made the day's first backup copy of the vault and cleared the notes deleted more than 30 days ago, both on the same thread that draws the screen. With about 1,400 files in an iCloud Drive folder, the copy took several seconds, and the first screen froze for 5 to 10 seconds on the first start of the day. Now both jobs run on a thread of their own, a few seconds after the start, and the screen stays usable. Nothing about the backup has changed: one copy a day, the last 10 kept, and Settings shows them.

**2. A goal keeps its star or target on a colour.** Before, on an aspiration or a goal with a date, choosing only a colour with **Icon…**, or pressing **No icon** after an icon, showed the first letter of the goal's name on the colour. Now the goal's own mark is drawn on the chosen colour: the star for an aspiration, the target for a goal with a date. One press on **No icon** brings the star or target back, and the colour stays. This holds everywhere the goal is drawn: the **Aspirations** and **Goals** lists, the goal's page, the goal rows in the Weekly review and the headings in the **Projects** list. Projects, areas and resources are unchanged. They have no mark of their own, so a colour alone still shows the first letter. A screen reader says "Icon: Star" or "Icon: Target" on the **Icon…** button.

**3. The Icon… button once something is chosen.** Before, a 22-point square tile sat inside a capsule frame, and the colour did not fill the shape, so there were gaps at the round ends. Now the button is the tile itself, 24 points, with a thin ring in the note's colour 2 points outside it. Until something is chosen, the button still reads **Icon…** in a dashed grey capsule, as before.

**4. Two-state buttons are solid, not dashed.** This covers: Edit (the pencil) in the note, **Note** / **Schedule** on the Calendar, **Month** on the day column, **Arrange** on the Map, **Hide finished** above a note's tasks, **All of them** on the **Goals** screen, and **The Waiting for list** on All actions. Before, the off state had a dashed grey border, which in the Mac window's toolbar looked like an empty placeholder. Now the off state is a thin solid grey line. The on state is unchanged: filled in the part's colour, with a stronger line. The one dashed shape left is the **Icon…** button while nothing is chosen. It is a placeholder, and it is meant to look like one.

**5. A date title stays on one line.** Before, the title of a daily or weekly note, which is a date such as "Monday 9 November 2026", wrapped onto two lines at 26 points when the Calendar's column was narrow. Now a date title keeps one line and shrinks a little (down to 70 %) when the column is narrow. Every other note's title still wraps to two lines, as before.

**6. Projects group headings wrap.** Before, in a narrow **Projects** column (about 280 points), the group's name, which is the aspiration's name, was cut off with "…". Now it wraps onto a second line.

**7. Search on the iPhone shows every group of boxes.** Before, the boxes under the search field wrapped onto many lines, the pane was 200 points tall, and the last groups (How the note stands and Tags) were hidden below its edge with nothing to say so. Now each group is one row: the group's name at the left (Tasks, Kind of note, How the note stands, Tags) and its boxes in a row that slides sideways. All four groups fit in the pane, which is now up to 240 points tall. The Mac is unchanged: wrapping tick boxes in a wider pane. The **Show the boxes** / **Hide the boxes** button is unchanged. It now has the name `search.boxes` for the tests.

**8. Checked.** Three new tests. A Mac screen test gives the test goal the colour red, then the Bike icon, then presses **No icon**. The **Icon…** button must say "Target" with only a colour, and again after **No icon**. The file keeps `icon-colour: red` and loses `icon:`. An iPhone screen test opens Browse › **Search** › **Show the boxes** and checks that the Active box of How the note stands is on screen and can be pressed. A rule test in Core fails if a dashed line comes back into the two-state button. Not covered by a test: the backup thread (a freeze cannot be measured in a test), the date title, the group heading wrap and the tile's ring. The target on a colour and the tile's ring were checked by eye on the iPad, by day and by night; the phone's Search rows on the iPhone, by day and by night. The date title and the heading wrap are two small layout rules, checked in the code only.

**Not yet.** Your wish for more colour and big premium elements is not in this build. A picture with three directions is on its way, so you can choose one for the next build.

**The version.** It shows as "PARAGON 1.0 (281)".

## Build 280 · 6 November 2026

**A new look: coloured panels with meaning.** PARAGON now has one text scale, one colour for each part, hand-drawn icons everywhere, and the same kind of edit window on every screen that has one. What PARAGON does has not changed. Only how it looks is new.

**One text scale.** Before, each screen chose its own sizes. Now there is one scale, kept in one place.

- Page title: 26 points, bold. The open note's title and the title of a screen that fills a column.
- Headings: 17 points, semibold, in the colour of the part. Before they were small grey words in capitals, 12 points. The capitals are gone.
- Text: 15 points. Note text, facts, fields.
- Small labels: 12 points, soft grey.
- Lists: 13 points for a row's title (semibold), 11 points for its second line.
- Code: 14 points, in Apple's monospaced font.
- On the iPhone the same names are Apple's own text styles, so the text grows and shrinks with the text size you set in the iPhone's settings.

**The note editor.** Edit and Read now draw with the same sizes, so the text no longer jumps when you switch. On the Mac: text 15 points; headings with #, ## and ### are 22, 18 and 15 points, semibold; code 14 points. Before, Edit used smaller sizes than Read. On the iPhone the editor follows Apple's text styles.

**Colour.** Each part keeps the colour it had. Three day shades are darker, so the 17-point headings read well on white: Goals gold (from #A7811A to #8F6E10), Inbox amber (from #C2701B to #B0631A) and Start the day orange (from #E06C00 to #D4640A). The widgets use the same colours.

**Panels instead of a colour wash.** Before, the whole note column had a light coat of the part's colour. That coat is gone. Colour now sits on panels: a panel is white by day and dark grey at night, with the part's colour laid lightly over it (7 % by day, 13 % at night). Corners are 10 points round. At night a panel has a thin line.

**The note's header (Mac and iPad).** Before, it was a row of small chips. Now it is the title at 26 points, and under it a facts panel in the note's colour. The panel's heading says what kind of note it is, for example "Project". Inside are the same facts as before: Status, In area or Part of, Serves, Horizon, Target, Measure, Looked at, Deadline, Tags, List and Icon. Each fact is a small grey label with its value under it. Where you can change a fact, it is a bordered pop-up or button. Before, these were coloured words with no border, so you could not tell what to press. **Tasks** and **Linked notes** are tinted panels too.

**The Goal and Aspiration pages (Mac and iPad).** This is the right-hand column in **Goals** and in **Aspirations**. Before, the page had a small gold title and a row of chips: **Target…**, **This year**, **Serves…**, **0 %**, **Set a measure…**, **Never looked at**. Now it has the same title at 26 points and the same facts panel as a project or an area page. The panel's heading says **Goal with a date** or **Aspiration**, with the **Icon…** button beside it. Inside are **Status**, **Serves**, **Horizon** (**This year** or **Long term**, a labelled pop-up now, so it is easy to find), **Target**, **Progress** (the per cent), **Measure**, **Looked at**, **Tags** and **List**. A notice such as **Target date passed** is a small orange capsule. Under the panel, an aspiration's **Reason** box is as before. Then the projects (on an aspiration, the goals) sit in a tinted panel headed **Projects**, with **Add a project…** at its foot. The thin vertical stripe that ran beside the projects under a goal is gone. In the lists, a goal's row is one title and one second line, for example "0 % · 2027-08-15 · in about 9 months", and an aspiration's row the same, for example "1 goal · Never looked at · Health". A goal that still needs an aspiration keeps its **Give it an aspiration** button at the right of its row, and a warning shows as an orange capsule there.

**Reading width.** On the Mac the header, the panels and the text stop at 680 points and sit in the middle of the column. Before, lines on a wide window could run very long. On a big screen the rest is calm margin.

**List rows.** Before, a row had a coloured stripe and up to six small facts. Now a row is a coloured dot (8 points) or the note's own icon, one title, and at most one quiet second line, for example "0 of 2 · Due in 12 d". A project shows its progress and what it needs (see **The Projects list** below). A goal shows its progress and its target date or horizon. An area shows how many tasks are open. A resource shows how many links it has. A daily note shows its date. The other facts are in the note's facts panel. An overdue date is red. Paused, Someday and Ended show as a small capsule at the right.

**The Projects list.** Before, each project was a card: a dashed icon tile, a **Next:** line, a gold goal chip, a progress bar and a thin green frame, and each group's name sat on a tan band. Now a project is a row like every other list. At the left is its own icon, or an 8-point green dot. Then one title and one quiet second line, for example "0 of 2 · Next: Define the outcome and the first step", or "All 3 finished · No next action", or, for a finished project, "Ended 20 October · 2 tasks finished". **On hold**, **Done**, **Missed** and **Dropped** show as a small capsule at the right. The small weekly bars stay at the right of the row when something has been finished. The group's name is a 17-point heading in the colour of what it is, the aspiration's gold or grey for **No goal**, with the count beside it. The band is gone. Pressing the heading still folds the group. A deadline, an overdue count, "Due after its goal" and the goal it serves (when the heading does not already name it) follow on the same line when there is room; a date that has passed turns the line red, and "Due after its goal" turns it orange. Tags and the other facts are in the project's facts panel.

**Edit windows.** New note, Make this note from a link, Close the day, Start the day, and Quick capture on the Mac.

- On the Mac, **Cancel** and the doing button (**Create**, **Done** or **Save**) are side by side at the top right, under the window's title in the part's colour. Before they were at the foot. **Escape** is Cancel. **Return** and **⌘S** do the doing button. **Tab** moves between text fields as it does everywhere on the Mac. The choice chips are buttons, not fields.
- On the iPhone, **Cancel** is on the left of the bar and the doing button on the right. Quick capture's own screen on the iPhone keeps its full-width **Save** button as before. Inside New note, the Quick capture form keeps its own **Save**.
- In the Date window, **Set** is now a filled button. Before it was plain.
- On the Mac, **Start the day** and **Close the day** open with the cursor in the first field, **Add an action for today** and **One line, if you feel like it**, so you can type at once. Before, the keyboard ring sat on **Cancel**. **Escape** still cancels, and **Done** works as before.

**The main button is always in colour.** When it cannot act yet, it is the same colour, paler (40 %). It is never grey. Before, Quick capture's **Save** on the iPhone turned grey.

**Empty screens.** Before, an empty screen had a large symbol, a headline, a paragraph and a loud button. Now it has the part's icon, one calm line, the explanation in small grey, and, where there was a button, a quiet bordered one.

**Hand-drawn icons everywhere.** Before, the app, the widgets and the share sheet used Apple's stock symbols. Now every icon is a hand-drawn mark from the AMS-Icons package, drawn on one grid with one line weight and round ends. There is no stock symbol and no emoji left. The icon you choose for a note from Apple's symbols in the icon picker still works. That is your choice, not the app's.

**On the iPhone.** Browse now has a large title that shrinks when you scroll. The long press that reveals Work is now on the version line at the foot of Browse, because the title could not take it. The tab bar icons are the hand-drawn marks too. At the top of each tab, **New note** and **Sync with Reminders** are now hand-drawn icons in the tab's colour, where they used to be words; the buttons of each tab wear that colour as well.

**The version.** It shows as "PARAGON 1.0 (280)" at the foot of the Mac sidebar and at the foot of Browse on the iPhone. Before, it showed "Build 279". It is not in Settings.

**Time Blocks and Calendar on the Mac.** Before, the buttons sat inside the page. Now they are in the toolbar at the top of the window, where Search, Quick capture and Sync already are. On **Time Blocks**: the day arrows with **Today**, **+ Block**, **Week** and the calendar-blocks button. On **Calendar**, for the right-hand column: **+ Block time** and the **Note** / **Schedule** switch. The page keeps the day's name and its summary. The iPhone and the iPad are unchanged.

**Search on the Mac.** Before, the filter boxes were dashed capsules with a small circle in each. Now they are the Mac's own tick boxes. The list of boxes ends cleanly above the results bar; before, the bar cut through the middle of the last row. A result's line shows only the words of a task; before, it also showed the raw task marker, "- [ ] ". The same boxes at the top of **All actions** are tick boxes too. The iPhone is unchanged: it keeps its chips.

**Fixed: a short window on the Mac.** Before, when the window was short, the header, **Tasks** and **Linked notes** kept all their height and the editor shrank until the text had no room at all. Now that top part scrolls, and the text always keeps at least 60 points.

**Not moved.** **Start the day** and **Close the day** stay in Today's date row. **Show all** stays in the Goals header. The **+** New note button stays over the list column. Search, Quick capture and Sync stay in the window toolbar.

**Checked.** A rule test fails if any text size is named outside the scale, or if any stock icon or emoji is used. Screen tests check the edit window's bar, the version line, Escape and ⌘S. Day and night were both drawn.

**What did not change: every function, every piece of data, every setting and every shortcut.**

## Build 279 · 3 November 2026

**Waiting for: what other people owe you, listed by person.** Most of your week is waiting for other people. A line such as "Waiting for Anna: the quote" is not something you can do, so PARAGON no longer treats it as your next step. It is listed by person instead, so nothing is forgotten.

**Make a line wait.**

- Right-click a task (press and hold on the iPhone) and choose **Waiting for…**.
- A small window asks **Who?**. Type a name, or press one of the people you already wait for. Then press **Add** (or Return). **Cancel** closes it. **Add** stays grey until there is a name.
- Under the field, one line says what will be written, for example: Writes "Waiting for Anna: the quote" with a follow-up date in a week.
- PARAGON changes the line to `Waiting for Anna: the quote`, adds the tag `#waiting`, and writes today as `@since(...)`: the day the waiting began.
- A task with no date gets a follow-up date one week from today. A task that has a date keeps it, and that date is now the follow-up date.
- Choose **Waiting for…** on a line that is already waiting and the window starts on that person. A new name changes the name. The day the waiting began does not change.
- On a waiting line the menu also has **Not waiting any more**. It takes off the words, the tag and the `@since` day. The date stays. If nothing but the name follows **Waiting for**, the name becomes the task's words.
- The Inbox's own line menu has no **Waiting for…**. File the line first.

**See them by person.**

- In **All actions** (the **Actions** tab on the iPhone) there is a new button with an hourglass, beside the heading. It is a switch.
- Switch on: the heading reads **Waiting for**. The boxes are not shown, because they sort actions and this list sorts people. The switch stays as you left it.
- First a count line, for example **4 things · 2 people**. Then one heading for each person, A to Z. The last heading is **Someone**: lines that name nobody. It says **No name given**.
- Every line is an ordinary task row. Tick it when the answer came, and the line is done.
- Under each line, a grey line: **Follow up Fri 6 Nov · waited 5 days**. When the date has passed it says **Follow up was 3 days ago**, in red. A line with no date says **No follow-up date**.
- Under each line, the small button **Follow up next week** moves the date one week on. If the date has passed, the week starts from today.
- Switch off: the screen is as before. When some line is waiting, one small line under the boxes says so, for example **3 waiting for other people**. Press it to open the list.
- Nothing waiting: the list says **Nothing is waiting for anyone** and how to make a line wait.
- While notes are still coming from iCloud, the list says so in orange, so a short list is never taken for an empty one.

**"Waited" needs `@since`.** A task line has no date for when it was made. So the list can only say **waited 5 days** when the line has `@since(2026-11-01)`. Without it the line does not say "waited" at all. PARAGON will not guess.

- **Waiting for…** writes `@since`.
- The **Waiting for** snippet now writes it too.
- Your own snippets file is not changed. If you want it there, add `@since({{date}})` at the end of the **Waiting for** line.

**Lines you wrote by hand are found too.** Any open task that starts with the words **Waiting for** is a waiting line, also without the tag. The name is the words before the first colon. A line with no colon has no name, and it goes under **Someone**. Anna and anna are one person. Lines in a project that is done, missed, dropped or archived are left out.

**A waiting line is never your next action.** Not even with `#next` on it.

- It is never the **Next:** task on a project's box, never one of the **Next actions** on **Today**, never a next action in **Start the day** or on **Plan**, and never the next task on the Goals and Aspirations screens.
- **Make this the next action** is not offered on a waiting line. Otherwise it would take `#next` off the real next action.
- A project where every task that is still open is a waiting line shows **Its one open task is waiting for someone** (or **All 3 open tasks are waiting for others**) and a grey **No next action**. It does not say "finished", because the project is not finished.
- A waiting line that has a date is still in the lists by date: **Overdue**, **Due today**, **All actions** and the Calendar. That includes **Overdue** and **Due today** on **Today**, in **Start the day** and on **Plan**. When its follow-up date comes, asking again is something to do.
- The **Next action** box under **Mark** in **All actions** is the `#next` tag. It is as before.

**The Goals and Aspirations screens and the weekly review do not warn about it.** A project where every open task is a waiting line shows the same grey line there as on the **Projects** screen, for example **All 3 open tasks are waiting for others**. It is not orange, and the weekly review does not flag it **No next action**. An area whose only work is such a project is not flagged either, because other people are working on it.

**The Help pages say it too.** The manual has the new switch, the list and the menu item. **Words in PARAGON** has **Waiting for**, **Follow-up date**, **Someone**, **Follow up next week**, **Not waiting any more** and **@since**. Some older sentences said "nothing is waiting" when they meant "nothing is left to do". They are changed, so that "waiting" has one meaning in Help. For the same reason the heading in **Close the day** that said **Waiting for tomorrow** now says **To do tomorrow**, and **Start the day** says "Nothing to do today." when there is nothing to pick.

**To try it:**

1. Open a task's menu and choose **Waiting for…**. Type a name and press **Add**. The line now starts with **Waiting for**.
2. Open **All actions** (the **Actions** tab on the iPhone). Press the hourglass button beside the heading. The person is a heading, and your line is under it.
3. Press **Follow up next week**. The grey line under it shows a new date.
4. Open the task's menu again and choose **Not waiting any more**. The line goes from the list.
5. Open the **Projects** screen. A project where every open task is waiting shows **Its one open task is waiting for someone**.

## Build 278 · 3 November 2026

**The iPad mini in landscape: the note column fits on the screen.** You use the iPad mini in landscape only. In the test pictures of build 276, in landscape, the note column was cut off on the right. About half of it was on the screen. The end of a note's name, the buttons at the top right of the note, and the end of **Add a task…** were off the edge.

- The reason: PARAGON left it to iPadOS to place the three columns. When the sidebar was shown, iPadOS pushed the note column to the right instead of making it narrower.
- Now PARAGON asks for the other way: the note column gets narrower, so the sidebar, the list and the note all fit side by side, as on the Mac. On the iPad mini the note column is about as wide as an iPhone screen.
- Nothing changes on the Mac or on the iPhone.
- **In portrait**, iPadOS still decides how the columns are shown. PARAGON is made for the iPad in landscape, as you use it.

**To try it**

1. On the iPad mini, press **Update** in TestFlight and open PARAGON. Hold the iPad in landscape.
2. Press **Projects** in the sidebar and then a project. The whole note is on the screen: its name, the buttons at the top right, and **Add a task…** at the bottom, all the way to the right edge.

## Build 277 · 2 November 2026

**Undo for two changes that happen in one press.** You asked for **Undo**, and you said PARAGON should not ask first when you delete a line in the Inbox. Both are done. The message at the bottom of the window now has an **Undo** button after these two changes, and it stays for about eight seconds.

- **The two small buttons over Overdue on Today** (the sun and the sunrise). They still move every overdue task to one date with one press, and they still ask nothing first. The message says how many tasks moved, for example "6 tasks moved.", and now has **Undo**. **Undo** gives every task **its own old date** back, not one date for all of them.
- **Delete in the Inbox.** This is the Delete key on the Mac, and **Delete** in the line's menu on the Mac and on the iPhone. It still asks nothing first. The message says "Deleted" and the line's name, and now has **Undo**. **Undo** puts the line back with its subtasks, with the same id, where it was.

**A correction.** In build 221 I wrote that after the move "every task is still there and can be moved again". That was not enough. Every task had its own old date, the press gives all of them the same new date, and nobody could have put the old dates back by hand. Now they can.

**What Undo will not do.** It only changes what is still as the press left it. It never writes over a change you made afterwards, or that another device made.

- A task you ticked off, gave another date, or deleted after the move is left as it is.
- If Undo cannot put everything back, the message says how many it put back and names the others, with the reason. For example: "5 of 6 tasks put back. “Send the invoice” was changed after the move, so it was left as it is."
- A deleted line is put back by adding it. If the Inbox has changed since (a capture from your other device came in, for example), the line goes near where it was and nothing is written over. If the line is already there, the message says so and adds nothing.
- The message after **Undo** has no **Undo** of its own. Pressing **Undo** twice does nothing the second time.

**When the Undo goes away.** After about eight seconds. Earlier, if another message takes the place of the first one, and when you open or close a vault.

**Where there is no Undo.** The buttons in **Close the day**, because that screen covers the message on the iPhone, so you could not see the button. A date set on one task. A task deleted inside a note.

**The Help pages** say it too: **Undo for one-press changes** in the manual, and the word **Undo** in **Words in PARAGON**.

**To try it**

1. Open **Today**. Make a task with a date long ago. On the iPhone, press the **+** button at the top left (it opens the New note screen with **Capture** chosen). On the Mac, press **Quick capture** in the toolbar. Then write `Pay the old invoice >2020-01-01` and press **Save**. It is now under **Overdue**.
2. Press the small sun over **Overdue**. The task moves to today and the message has **Undo**. Press **Undo**. The task is under **Overdue** again, with its old date.
3. Open the **Inbox**. On the Mac, pick a line and press the Delete key. On the iPhone, press and hold a line and choose **Delete**. Press **Undo** in the message. The line is back.

**Your reason is on the Aspirations page.** Every goal note you make has a part called **Why**, with a question under it: "What changes in my life when this is true?" You answer it once, in the note. Until now no screen showed the answer again. Now your own words stand at the top of an aspiration, under its name.

- Open **Aspirations** and choose an aspiration. Under its name there is a new line with the word REASON. It shows what you wrote, in the deep gold of an aspiration. It shows four lines at most, so a long text cannot push the goals off the screen.
- Press **Reason…** and the whole text opens right there. Write it, then press **Save**. **Cancel** closes the box and writes nothing. Return does not save. Press **Save**.
- When no reason is written, a dashed grey line says **No reason written yet.**, and the button says **Write the reason…**.
- The question the Goal template puts under **Why** is not a reason. It counts as nothing written, so PARAGON never shows that question as if it were your answer. The same goes for the question in your own Goal template, if you changed its words.
- **Save** puts your words in place of the question. A note that has no **Why** part gets one, above its first other part. You can also write it by hand in the note's text, under `## Why`.
- **Save** with an empty box takes the reason away. When nothing was written before, it changes nothing, so the question stays.
- If you changed the reason on your other device while the box was open here, nothing is written. An orange line says what it is now, and your words stay in the box. Press **Save** again to use yours instead.
- While iCloud is still bringing a newer copy of the note, the button is grey. When no reason is shown yet, an orange line says why. Try again in a moment.
- On the iPhone there is no aspiration page. The reason is the first thing inside the aspiration when you open it in the list.
- It is only on the Aspirations page. **Start the day** and the **Weekly review** do not show it, and a goal with a date does not show one yet.

**What changed inside the app.** The Standard of an area and the Reason of an aspiration now use the same code to read and write their part of the note. So they work the same way. Nothing changes for the Standard.

**To try it:** open **Aspirations** and choose an aspiration. If you once answered the question under **Why** in its note, those words should be under its name. If you never did, it should say **No reason written yet.** Press **Write the reason…**, write one sentence, and press **Save**. The sentence should now be under the name. Open the aspiration's note and check that the same words are under `## Why`.

**A time of day on a task.** PARAGON could always read a time on a task, as in `>2026-11-04T14:00`, and show it. Nothing in the app could write one, so you had to type it by hand. Now the date window has a new line, **At**.

- **How to open the date window:** on the Mac, right-click a task, choose **Reschedule**, then **Pick a date**. On the iPhone, hold the task and do the same. In the Inbox, press a line and then **Pick a date**.
- **Under the calendar there is the new line, At.** It has a small field for the time, four quick times (**09:00**, **12:00**, **14:00** and **16:00**) and a button, **No time of day**.
- Press a quick time, or write your own time, like `14:30` or `9:30`. If what you write is not a time, a red line says how to write it and **Set** stays grey.
- Press **Set**. The date and the time are written together. Return in the field does the same. On the iPhone, when the keyboard is up, there is a **Set** button above the keys too.
- **If At is empty, the task has no time of day.** It is due on that date, for the whole day. **No time of day** empties the field. Then press **Set**: the date stays and the time goes. It is not the **No time** in **How long**: that one takes away how long a task takes.
- **No date** takes both the date and the time off.
- The task now shows its time beside the date, with a small clock: in every list, in the note, and in the Inbox. The Inbox line showed only the date before.
- The time is written on the task's line, after the date, as `T14:00`.

**Apple Reminders rings at that time**, for a task in a note that syncs to Reminders. After the next sync, a task that has a time gets an alarm in Reminders at that time. This is new for tasks that had only a date: they did not ring before. A note marked Not synced, a Resource and a Goal never go to Reminders, so their tasks have no alarm. The sync itself is not changed.

**Plan draws a task that has a time.** On the day it is due, **Plan** shows a small card at that hour, in the **Time blocks** lane.

- The card is as long as the task's own time (`~45m`), or half an hour when the task has none.
- It does not look like a block of yours. There is no orange. It has a thin border in the colour of the text, a faint tint behind it and a small circle. It is a fixed point in your day. It cannot be moved or made longer.
- Press the card to open the task's note. To tick the task, use the **Actions** column.
- Two things at the same hour share the width, as everything on **Plan** does.
- Only open tasks are drawn. A task that ends before 06:00 is not drawn, because this screen starts at 06:00. It is still in the **Actions** list.
- If a block of yours has the same name as the task and lies over its hour, only the block is drawn. One task is not shown twice.
- Work notes never appear.

**Start the day keeps the hour free.** A task with a time is a fixed point, so **Start the day** no longer puts a block on top of it.

- The blocks go around such a task, as they go around a meeting. The sum at the bottom of the screen counts its hour as taken.
- **A task you pick that has a time goes into the plan at that time,** if the hour is free. If the hour is taken, or the time has already passed, the block goes into the first free time, as before.
- The hour of a task you are picking is not counted as taken. Otherwise it could never go where it is due.
- While a note is still coming from iCloud, a task with a time in it is not known yet, so its hour is not kept free. The message after the button says so. Look at **Plan** when the note has arrived.

**The Calendar section's day** draws a task with a time as long as the task's own time too (`~45m`). Before, it was always half an hour there, and on **Plan** it is as long as the task, so now both say the same.

**What does not change.**

- The other date windows have no **At** line: a project's deadline, a goal's target date and the others. They look and work as before.
- **Quick capture** has no **At** line. Write `>2026-11-04T14:00` in the capture, or set the time afterwards in the date window.
- **Reschedule** (Today, Tomorrow, Next Monday, In a week), the Inbox buttons **Today** and **Tomorrow**, and **Move to today** over **Overdue** keep the time. A call at 14:00 moved to tomorrow is a call at 14:00 tomorrow. **Remove date** takes the time off with it.
- **Today** and **All actions** list tasks as before. The **Today's plan** widget shows blocks and events only.

**The Help pages** say it too: **The date window and its At line** in the manual, a line in **Plan the day**, and the word **At** in **Words in PARAGON**.

**To try it** (do it before 16:00, so the time is still ahead of you):

1. Open the Inbox and press a line. Press **Pick a date**. Under the calendar, press **16:00** and then **Set**. The line now shows today's date and 16:00, with a small clock.
2. Open **Plan** (on the Mac, **Time Blocks**). In the **Time blocks** lane, at 16:00, there is a small grey card with the line's name. Press it: the Inbox opens.
3. Open **Start the day**. Pick tasks that together take more than the time left before 16:00, and press the button at the bottom. No block covers 16:00. A block that does not fit before it goes after it.
4. Open **Start the day** again and pick the Inbox line itself. It asks how long it takes: choose a time. Press the button at the bottom. It goes into the plan at 16:00, and **Plan** shows an orange block there instead of the grey card.
5. Open the date window on another task, press a quick time, then **No time of day** and **Set**. The task shows only the date.

## Build 276 · 2 November 2026

**Four small faults fixed, and icons for more kinds of notes.** You asked for all the small items together. Each one is separate: none of them needs the others. This build also holds build 275 (further down), which was not sent on its own.

**A goal with a date can change how far ahead it reaches.** Until now **This year** or **Long term** was only a grey word. Nothing in the app could change it after the goal was made.

- Open a goal with a date. The words **This year** or **Long term** are now a button, in gold.
- On the Mac, open the goal in **Goals**. The button is a small capsule under the goal's name, beside the target date. The same button is at the top of the note itself. Press **Note** at the top of the goal's page to see it.
- On the iPhone, open the goal. The button is at the top of the note.
- Press it. You see both choices, with a short line under each: **This year** is one or two years, **Long term** is three to ten years. A tick shows the one the goal has now. Press the other one to change it. The window closes by itself.
- The choice is kept as `horizon:` in the note's settings block. A goal with no `horizon:` line counts as **This year**. When you press **This year** on it, the line is written, so the note says what the screen says.
- An aspiration does not get the button. An aspiration is not a longer goal, it is another kind of note. If it changed, it would move to the other list.

**The Weekly review no longer says "No next action" about every area.** In step 6, nearly every area was marked **No next action** in orange. The reason: the app only looked at the area's own text, and an area's work lives in its projects.

- An area is now marked **No next action** only when nothing is waiting anywhere in it. That means: not in its own text, not in a project in it that is running or on hold, and not in a sub-area (its text or its projects).
- A project that is done, missed, dropped or archived does not count. It is over.
- "Waiting" means the same as **Next:** on a project's box in the **Projects** list. A subtask under a ticked task counts. A subtask under a cancelled task does not.
- Projects are judged as before. An area on hold is still not judged.
- The orange triangle on an area row follows this rule at once.
- An area row no longer says how many tasks are open. It counted only the area's own text, and the work is in its projects, so it said "0 open" next to a clean tick. Nothing else in the review changes.

**An event that began yesterday is drawn from the top of today.** A meeting that began at 23:00 yesterday and ends at 01:00 today was drawn at 23:00 today. A meeting that ends tomorrow went past the bottom of the **Calendar** section's day, or was drawn as a small half-hour box on **Time Blocks**.

- In **Calendar**, an event from yesterday starts at 00:00 on this day. One that goes on past midnight ends at 24:00.
- On **Time Blocks** and in **Plan the day**, the Calendar lane does the same. That screen starts at 06:00, so the box is drawn from 06:00 on, with the event's times on this day written in it. An event that ends before 06:00 is not drawn there.
- The time written under the event's name is still its real time, for example 23:00–02:00.
- A task with a time, such as 23:50, is also kept inside the day.
- **Start the day** and the **Today's plan** widget already did this. All four now use the same rule.

**A click on the widget does not open a second window.** On the Mac, a link such as the **Today's plan** widget's could make a second PARAGON window beside the one you had open. Nobody has seen it happen, but the system does it unless the app says otherwise.

- When PARAGON already has its window open, the link now goes to that window and brings it to the front. This also works when the window is minimized, or hidden behind **Plan the day**.
- **Plan the day**, Help and Settings do not receive these links.
- When no PARAGON window is open at all, a window opens, as before.
- The menu bar clock's **Show PARAGON** works as before.

**To try it:**

1. Open a goal with a date. Press **This year** and choose **Long term**. The button should now say **Long term**. Choose **This year** to go back.
2. Open **Weekly review**, step 6. An area whose projects have tasks should not have an orange **No next action**. An area with nothing at all in it should.
3. Make an Apple Calendar event from 23:00 yesterday to 01:00 today. In **Calendar** it should start at the top of the day and end at 01:00.
4. On the Mac, click the **Today's plan** widget while PARAGON is open. You should see **Time Blocks** in the window you had open, and no second window.

**Icons for goals, aspirations and resources.** You asked if goals, aspirations and resources should have icons too, as projects and areas have since build 274. They can now. It is the same **Icon…** button and the same picker.

- **Where to find it:** on the Mac, open an aspiration or a goal with a date. Its page has **Icon…** among the buttons at the top, beside the date and the measure. For a resource, open it: at the top of the note, right after the kind of note (**Resources**), press **Icon…**. On the iPhone, press a goal with a date or a resource to open it. For an aspiration, press and hold its row and choose **Open the note**. Then press **Icon…** at the top, right after the kind of note (**Aspiration**, **Goal with a date** or **Resources**). The picker is the one you know: **Automatic** and fifteen colours, **Find an icon**, **No icon** and **Cancel**.
- **One press is one choice,** as before. **Cancel** writes nothing. The same icon and colour again writes nothing.
- **Automatic** is the colour of the kind of note: gold for a goal with a date, a deeper gold for an aspiration, and blue for a resource.

**Where the icon is shown**

- **Aspirations and goals: instead of the star or the target.** At the left of each row in the **Aspirations** list and the **Goals** list. At the top of an aspiration's page. In front of each goal in an aspiration's chain. On the goal rows in steps 3 and 4 of the **Weekly review**. A goal with no icon looks exactly as before.
- **Resources:** at the left of a resource's row in the **Resources** list, instead of the thin blue line. A resource with no icon keeps the line.
- **Recent, the Archive, and a search inside a list:** a note that has an icon shows it instead of the thin coloured line. This now includes projects, because every kind that can have an icon follows one rule.
- In the **Icon…** button at the top of the note.

**Where the star and the target stay.** The **Map**, the sidebar, the **Search** screen, the lists of linked notes and the small **Serves…** buttons keep the star, the target, the flag, the four squares and the books. There the symbol tells you what kind of note it is. The column headings in **Aspirations** and **Goals** keep theirs too. The row you are in and the words at the top of the note still say if a note is an aspiration or a goal with a date.

**To go back to the star or the target:** press **Icon…** and then **No icon**. If you also chose a colour, press **Icon…** again and press **Automatic**. Until then the colour stays, and the row shows the first letter of the name on it.

**Notes in the Archive** keep the icon they had and show it in the **Archive** list. A new icon cannot be chosen there, because the **Icon…** button is not offered on an archived note.

**In the file:** the same two lines as for a project, for example `icon: hand:bike` and `icon-colour: blue`. The old `emoji:` line is still shown only on a project or an area. A goal or a resource that has such a line, written by hand, does not show it. Choosing an icon takes that line away, as it does on a project.

**The Help pages** say it too: **Your own icon** in the manual, and the words **Icon**, **Automatic** and **No icon** in **Words in PARAGON**.

**To try it:** open **Packing list** in **Resources** and press **Icon…**. Write **bike** in **Find an icon** and press the Bike icon. The **Resources** list now shows the bike at the left of the row, instead of the blue line. Then open an aspiration (on the iPhone: press and hold its row and choose **Open the note**), press **Icon…** and pick any icon. The **Aspirations** list and the aspiration's page show it where the star was. Press **Icon…** and **No icon** to see the star come back. If you chose a colour as well, press **Automatic** too.

## Build 275 · 27 October 2026

**Two small things that were left over.**

- **An aspiration no longer has a per cent bar on its page.** The manual has said for a while that an aspiration has no per cent, because you never finish one. The page that opens when you press an aspiration still drew a bar. It is gone. A goal with a date keeps its bar.
- **The widget follows the review rhythm.** If you change how often a kind of note gets a look, in Settings, the number on the **What is waiting** widget is made again a few seconds later. Before, it waited for the next change to a note.

## Build 274 · 27 October 2026

**Icons for projects and areas.** You asked for many icons that look hand drawn, in colours you can change, with a search. A project and an area can now have its own icon on a colour. The button that said **Emoji…** now says **Icon…**.

The icons come from a small collection of my own that your other apps can use too: https://github.com/marsch124/AMS-Icons. It has about 130 hand-drawn icons (the ones from your Packing app) and about 300 of Apple's symbols, for work, learning, health, money, the garden and technology.

- **Where to find it:** open a project or an area. At the top, right after the word **Projects** (or **Areas**), press **Icon…**. A picker opens. On the Mac it is a small window under the button. On the iPhone it slides up from the bottom and fills the screen.
- **At the top of the picker** you see the icon you have now, on its colour, and the name of the note. **Cancel** is on the right.
- **Colour:** **Automatic** and fifteen colours, in two rows. Each colour is a small tile with the icon on it, so you see how it will look. **Automatic** is the colour of the kind of note: green for a project, pink for an area.
- **Icon:** a field called **Find an icon**, then **No icon**, then the icons in groups. First the hand-drawn ones (**Hand-drawn · Travel**, **Hand-drawn · Outdoors** and so on). Then Apple's symbols (**Apple symbols · Work and projects** and so on).
- **Find an icon** finds an icon by its name and by words that are not shown. English and Swedish words both work. **bike** and **cykel** find the same icon. If nothing matches, the picker says so.
- **One press is one choice.** Press a colour, an icon or **No icon**: it is written to the note at once and the picker closes. To change the colour and the icon, open the picker twice.
- **Cancel** closes the picker and writes nothing. On the Mac the Escape key does the same, when the search field is empty.
- **No icon** takes the icon away. The colour you chose stays, and the tile shows the first letter of the name on it. Press **Automatic** to take the colour away as well.

**Where the icon is shown**

- In the project's tile in the **Projects** list. The tile is the icon on its colour.
- In front of each project on its area's page.
- At the left of an area's row in the **Areas** list, and in front of a sub-area's row on its parent's page. An area with no icon keeps its thin pink line.
- In the **Icon…** button at the top of the note. Until you choose something it is grey with a dashed edge and says **Icon…**.
- A project that is on hold, missed, dropped or archived is grey in the **Projects** list when its colour is **Automatic**. A colour you chose yourself stays as you chose it.

**An icon replaces an emoji**

- A project that already has an emoji from before keeps showing that emoji. Nothing in a note you do not touch is changed.
- When you choose an icon, a colour or **No icon** for that project, the old emoji line is taken out of the note.
- Pressing **Automatic** when the colour is already **Automatic** changes nothing, so the old emoji stays.
- There is no emoji list any more. The picker is the only button that gives a project a mark.

**Only projects and areas have an icon.** Aspirations and goals keep their star and their target. Resources keep their blue. Work notes get no icon.

**In the file:** the choice is kept in the note's settings block, for example `icon: hand:bike` and `icon-colour: blue`. With **Automatic** there is no `icon-colour` line. You can write these lines yourself: `hand:` and the icon's name, or `symbol:` and the name of an Apple symbol, for example `symbol:figure.run`. A line PARAGON cannot read, for example an icon from a newer version, stays in the note and is shown as a dashed circle. It is never removed by itself.

**The same icon and colour again writes nothing,** so the note's date does not change and iCloud has nothing to send.

**The Help pages say Icon.** **Your own icon** in the manual replaces **Your own emoji**, and **Words in PARAGON** has the new words **Icon**, **Automatic** and **No icon**.

**For the Xcode project:** PARAGON now uses the icon collection as a package. It is fixed to one exact version, so the icons in the app only change when I choose a new version. Only the app uses it, not the share extension and not the widgets. The Xcode project file is made again automatically after this change.

**To try it:** open a project and press **Icon…**. Write **bike** in **Find an icon**. Press the Bike icon. The picker closes and the button shows the bike. Open the **Projects** list: the project's tile is now a bike on a green square. Open the picker again, press **Blue**, and the tile turns blue. Press **Icon…** once more and press **Cancel**: nothing changes. Then open an area, for example Health, and give it an icon too. It shows at the left of its row in the **Areas** list.

## Build 273 · 27 October 2026

**Today's plan, a new widget on the Mac.** The second of two builds about widgets. It shows the time block you are in now, or the next one, and a small ruler of the next hours. It is for the Mac only, as you said.

- **Where to find it:** right-click the desktop and choose **Edit Widgets**, or open Notification Centre and choose **Edit Widgets** at the bottom. Search for **PARAGON**. The new widget is called **Today's plan**. It comes in three sizes.
- **At the top** it says **Today's plan**. Under that, in big orange letters, is the block that is on now, or else the next one, for example **Swim**.
- **Under the name** a few words say when it is: **Now · 20 min left**, **Now · until 11:00**, **in 25 min** or **at 14:00**. When the words do not already show a time, the start and the end are shown under them, like **09:30 – 10:15**.
- **Under that, in grey,** comes the block after it, for example **Then 11:00 Write the report**.
- **The big line shows your plan blocks only.** It names the same block as the **Now** and **Then** lines on **Today**. Your calendar events are never in the big line.
- **The ruler** is on the right in the medium widget (the next three hours) and below the words in the large one (the next six hours). The small widget has the words only.
- **The ruler has two lanes,** like **Plan the day**: **Calendar** on the left and **Time blocks** on the right. A plan block is an orange box with an edge. A calendar event is a purple outline with no fill. When your desktop is not in front, macOS draws widgets in grey. Then the shape still tells them apart.
- **A thin blue-grey line with a dot** is the time right now.
- **It moves by itself,** also when PARAGON is closed. The words count down every minute for the next hour, and after that the line and the words are made again every quarter hour. macOS decides when it really draws them. If it is late, **in 25 min** can be up to a quarter of an hour old. The line and **at 14:00** stay right.
- **Click the widget** and PARAGON opens on **Time Blocks**, on today.
- **It follows your changes.** Add, move or remove a block in **Plan the day**, or change an event in Apple Calendar. A few seconds later the widget shows it.
- **On a day with no blocks** it says **No blocks planned today.** and **Click to plan the day.** After the last block it says **Nothing more planned today.**
- **A block that is also in Apple Calendar** shows in both lanes, as it does in **Plan the day**. The big line uses the block only, so it does not show it twice.
- **Calendar lane:** it needs **Show the day's events in Today and in daily notes** to be on in Settings, and Calendar access to be allowed. If not, the lane says **Calendar not shown**, on the medium widget inside the lane and on the large one above it. The widget never asks for Calendar access.
- **Where the titles go:** on the Mac, the titles of today's blocks and events are kept in the same small file that the other two widgets read. The file stays on this Mac, inside PARAGON's own shared folder. PARAGON on the iPhone does not write them, because the iPhone has no widget that draws them.
- **In Settings,** in the part called **Widget**, there is a new line, **Today's plan**. It says what the widget has, for example **3 blocks · 2 events** or **3 blocks · Calendar not shown**. It says **Not written yet** until PARAGON has written the file once.
- **The two other widgets** do not change.
- **Start the day and the widget read your calendar events the same way.** So **Start the day** will not put a block on a meeting that the widget shows somewhere else.

**The first time after an update,** macOS may not list **Today's plan**. Open PARAGON, quit it with ⌘Q, and open it again. Then look in **Edit Widgets** once more.

**To try it:** make a plan block that starts about 20 minutes from now, in **Plan the day**. Put **Today's plan** on the desktop. After a few seconds the big line should show the block with **in 20 min** or about that. Wait for the start time. The words should change to **Now**. Then click the widget. PARAGON should open on **Time Blocks**. Please send me a picture of each of the three sizes, so I can see how they look.

## Build 272 · 27 October 2026

**Build 271 was not sent to TestFlight.** One of my own checks on the Mac failed. The check looked for a row in the sidebar that had scrolled out of sight. The app was not at fault, and the check is mended. Everything that was new in build 271 is in this build as well: **What is next for this goal?**, the **Standard** of an area, and the widgets that follow every change. They are described under Build 271 below.

**How was the week?** You said yes to a box for the week itself, under the lines from each day. It is in step 7 of the **Weekly review**.

- Open **Weekly review** and open step 7 (**7. Look back at last week**, or **this week**, or a week number). Under the evening lines there is a new box: **How was the week?**
- Press it. A field opens, with **Cancel** and **Done** above it. Write a line or two, then press **Done**. **Cancel** closes the box and keeps nothing.
- The words go into that week's note, under a heading called **Looking back**. It is the same heading **Close the day** uses for a day. Nothing else in the note is changed.
- A weekly note already has a heading called **Review**, with two questions: **What went well?** and **What to change next week?**. PARAGON does not write there. Your words go at the end of the note, below those two questions, so the two can never be mixed up.
- The box belongs to the week that step 7 shows. Press **‹** to an older week, and you write in that older week's note.
- If that week has no note yet, one is made when you press **Done** with words in the box. It is never made for an empty box.
- Empty the field and press **Done**: your words and the heading **Looking back** are taken away again.
- This also works for a line you typed by hand in the note with a space at its start or end. Before, the box could not take such a line away, and editing it left the old line below your new one. **Close the day** had the same fault and is mended too.
- If the week's note is still coming from iCloud, the box says so in orange and cannot be pressed yet.
- If the words cannot be written, the box stays open with your words in it, and says why.
- If a line was written in that note on your other device while the box was open, it is kept. Your words go below it.
- **Close the day** works as before. The rule for a line you have not seen is now kept in one place that both screens use, and it has tests of its own.

**To try it:** open **Weekly review**, press the heading of step 7 to open it, and press **How was the week?**. Write "A calm week" and press **Done**. The box should show your words. Open **Calendar** › **Notes** and the weekly note for that week. At the very end it should have a heading **Looking back** with your words under it, and the two questions under **Review** should be as they were. Then press **How was the week?** again, empty the field, and press **Done**: the heading should be gone from the note.

**Five small faults fixed.** None of them is a new screen. Each one was a place where two parts of PARAGON did not agree.

**An archived Done project still counts for its goal.** Before, **Archive** replaced the word Done with Archived. A finished project then stopped counting for its goal, and it lost the day it ended.

- **Archive** now moves the note to the Archive folder and leaves **Done**, **Missed** or **Dropped** as it is. The day it ended stays too. A project that is active or on hold is marked archived, as before.
- The goal counts an archived Done project as finished again, and shows it with the other finished projects. The per cent on the goal is the same as before you archived the project.
- A project that was **Missed** or **Dropped** stays that way when you archive it. It is not counted in the per cent of its goal, as before. The goal now lists it with its other ended projects.
- Step 7 of the **Weekly review** lists such a project in the week it ended.
- **Search** still finds it with the **Archived** box, and also with **Done**.
- In the **Archive** list, such a note now shows **Done** where it showed **Archived**.
- Notes you archived before this build are not changed.

**The Serves… list offers the right goals.** On a project, an area or a goal, **Serves…** used to list every goal note. That included goals that were Done, Missed or Dropped, and it listed them in the order the notes sit in the vault.

- It now lists only goals that are still running, in the same order as the **Goals** and **Aspirations** screens. It never lists the note itself.
- A project sees the goals with a date first, then the aspirations. An area or a goal sees the aspirations first, then the goals with a date.
- If the note already serves a goal that has ended, that goal stays in the list with its ending in brackets, for example "Walk the Kungsleden (Done)". The tick does not disappear.
- This is the same list in the header button and on the right-click menus. The lists on the **New note** screen were already like this.

**A name that is already used no longer opens an alert on the New note screen.** The lists **Serves…** and **In area…** have a field at the top to make a new goal, aspiration or area. Before, a name that was already used could open an alert behind the box.

- If a goal, aspiration or area of the same kind already has the name, that one is chosen and nothing new is made.
- An aspiration and a goal with a date cannot have the same name, because both are kept in the **Goals** folder. The box says so in orange, for example "Stay fit" is already an aspiration. Use another name. Your words stay in the field.
- If the goal with that name is Done, Missed or Dropped and still in the **Goals** folder, it is not in the list. The box says so in orange too. A goal or an area that you put away with **Archive** is not looked at, so its name can be used again.
- If the note cannot be made for another reason, the box says why in orange. There is no alert.
- The orange line goes away when you change the name.
- A project called Health does not stop you from making an area called Health.

**The widgets use the colours of the app.** Four colours in the widget were a few shades off: the gold of goals, the green of projects, the pink of areas and the blue of resources.

- They are now the same colours as in the app, in light mode and in dark mode. Before, the widget used the light mode colours in both.
- A task that lives in the Inbox note, in a daily note or in an archived note now gets the colour of its kind in the widget. Before, it got the green of a project. Its symbol was already right.
- The widgets that count how many things are waiting keep the same numbers and words. Their colours take the new shades too, in light and in dark mode.

**Help shows a long bullet as one bullet.** Before, Help ended a bullet at the first line break in the file. A long bullet then showed as one short line, with the rest of it as a plain paragraph below.

- A bullet now goes on over the lines that are indented under it. About 260 bullets in the manual and in this version history were shown wrongly before.
- A bullet of one line looks the same as before.
- Search in Help now also finds a phrase that goes from one line of a bullet to the next.

**To try it:**
- Archive a project that is **Done** and has a goal. Open the goal. It should still show the same per cent, and the project among the finished ones.
- Open a project and press **Serves…**. The list should have no goal that is Done, and not the project itself.
- Press **⌘N**, choose **Project**, press **Serves a goal…** and type the name of an aspiration you have, then press **Add goal**. The box should say in orange that it is already an aspiration. No alert should open.
- Open **Help** › **Version history** and look at a long bullet. It should be one bullet.

## Build 271 · 27 October 2026

**The widgets follow every change.** The first of two builds about widgets. Before this build, a widget did not change after you ticked a task until the next sync or the next time you started PARAGON. This build does not add a new widget. It makes the two widgets you have show changes sooner.

- Tick a task in PARAGON on the Mac. The **Today's actions** widget shows the change a few seconds later. The same is true when you change a task's date, add a task that is due today or is a next action, or when a line comes into the Inbox or leaves it. A plan block is not in these two widgets, so adding one changes nothing there.
- It is the same on the iPhone.
- The few seconds are on purpose. While you type in a note, PARAGON waits until you stop. Then it writes one new summary for the widgets, and only when the widgets would show something different.
- When you leave PARAGON, for another app or for the Home Screen, or when you quit it, it does not wait. It writes at once. So you can tick a task and look at the widget straight away.
- **After midnight** the widgets show the new day by themselves, as long as PARAGON is running. If PARAGON was not running at midnight, the widget still says **Nothing since you last opened PARAGON** until you open it.
- In **Settings**, in the part called **Widget**, **Last written** now shows when something last changed. An old time does not mean that the widget is not working. It means that nothing it shows has changed since then. The small grey line at the foot of every widget, for example **written 09:41**, means the same.
- **Write it again now** still writes at once, also when nothing has changed.
- The text under it now says: "The widget reads this file. It is written again a few seconds after a change that the widget would show. Last written is the time of the last such change, so an old time does not mean the widget is not working."
- When you close a vault, PARAGON does not write an empty summary. The widgets keep the last picture, as before. They do not show "Nothing due" for a vault that is just not open.
- The manual said that the summary is written "when you tick a task". That was not true until now. The manual now says what really happens.

**To try it:** put **Today's actions** on the Mac desktop. Tick a task that is in it. Look at the widget after about three seconds. It should have one line fewer. Then open **Settings** and look at **Widget**. **Last written** should show the time of the tick.

**What is next for this goal?** The next of the eight ideas you chose. When you finish a project and its goal is left with nothing, PARAGON now asks what comes next.

- Mark a project **Done**, **Missed** or **Dropped**. If the goal it worked for now has no other project working on it, a short question comes up on the screen you are on: **What is next for this goal?** Under it PARAGON says, for example: "Nothing is working on “Walk the Kungsleden in one go” now."
- It does not matter where you marked the project: in its own note, in **Projects**, or in the weekly **Review**.
- **Add a project…** opens **New Note** on **Project**. The goal is already chosen in the button that otherwise says **Serves a goal…**. Write the name and press **Create**.
- **Mark the goal done** is there only after **Done**. It marks the goal itself Done and writes its own day. A short message at the bottom of the window says so.
- **Not now** closes the question and changes nothing. The goal's own page still has **Add a project…**.
- The question comes only when a project goes from working to over. Changing a project from **Done** to **Missed** does not ask again, and a project in the Archive does not ask.
- A project that is **On hold** still counts as working on the goal, so no question comes. An area does not count, because an area keeps a standard and does not deliver a goal.
- If the goal has itself ended or been archived, nothing is asked.
- While notes are still coming from iCloud, or iCloud is updating some, nothing is asked. PARAGON cannot know yet that nothing else works on the goal. The goal's own page still has **Add a project…**.
- If you mark several projects in the weekly **Review**, the question comes once for each goal that is left with nothing.
- An aspiration is never finished. If a project that serves an aspiration directly ends, and nothing else works towards it, the question reads **What is next for this aspiration?**. The buttons are **Add a goal…** and **Not now**, and there is no **Mark the goal done**.
- Marking a goal Done with **Mark the goal done** does not start a second question about the aspiration above it.
- If you press a morning or evening reminder while the question is on screen, the reminder opens when you have answered it.

**To try it:** open a goal that has only one project working on it. Open that project and press the status button in its header, then choose **Done**. The question should come up at once. Press **Add a project…** and check that **New Note** opens on **Project** with the goal already chosen. Try the same with a goal that has two projects: no question should come until the second one ends.

**An area has a Standard.** The next of the eight ideas you chose, and the last of three builds about areas. A Standard says what "good" looks like in an area, for example "Three runs a week, one rest day, a yearly check-up."

- Open an area, for example Health. At the very top of its page there is a new line with the word STANDARD.
- Press **Standard…** and the whole text opens right there. Write it, then press **Save**. **Cancel** closes the box and writes nothing.
- The line shows the first sentence of what you wrote, on two lines at most. When there is more, it ends with "…".
- When nothing is written, a dashed grey line says **No standard written yet**, and the button says **Write the standard…**.
- Every area you made from the Area template has a question under Standard: "What does "good" look like in this area?" That question is not a standard. It counts as nothing written. The same goes for the question in your own Area template, if you changed its words.
- **Save** puts your words in place of the question. A note that has no Standard part gets one, above its first part.
- **Save** with an empty box takes the standard away. When nothing was written before, it changes nothing, so the question stays.
- The standard is kept in the note's text, under `## Standard`. So both devices agree, and it is in your backups. You can also write it there by hand.
- If you changed the standard on your other device while the box was open here, nothing is written. An orange line says what it is now, and your words stay in the box. Press **Save** again to use yours instead.

**The Weekly review.** In step 6, **Look over the areas**, each area now shows its Standard under its name: "Standard:" and the first sentence. When none is written, a dashed grey **No standard written yet** says so. This is so you can check the area against what you wrote, while you look it over.

**To try it:** open Health in **Areas**. It should say **No standard written yet**. Press **Write the standard…**, write one sentence, and press **Save**. The sentence should now be at the top of the page. Then open the **Weekly review**, open step 6, and check that the same sentence is under Health.

## Build 270 · 27 October 2026

**You can say "I looked at it" from the note itself.** The next of the eight ideas you chose. Before this build, the date you last looked at a note could only be set in the **Weekly review**, with **Mark reviewed** on the right-click menu.

- Open an aspiration, a goal or an area. At the top there is a new grey button with an eye. It says when you last looked at the note, for example **Looked at 12 days ago**, or **Never looked at**.
- Press it. A small box says how often that kind of note gets a look, and when the next look is due. For example: "Goals with a date get a look every 3 months. The next look is due in 78 days."
- Press **I looked at it today** in the box. The button then says **Looked at today**, and the note leaves **Due for a look** in the **Weekly review**.
- When the note already says today, **I looked at it today** is grey, because pressing it would change nothing.
- On the Mac the same button is also on an aspiration's page in **Aspirations** and on a goal's page in **Goals**, under the name. There it is a small capsule, with a dashed line while the note has never been looked at.
- **I looked at it today** is also on the right-click menu of a row in **Aspirations**, **Goals** and **Areas**.
- **On the iPhone, press and hold a row** in **Aspirations** or **Goals** for the same menu. For an aspiration, this menu also has **Open the note**: on the iPhone, the **Aspirations** list had no way to open the note before.
- A goal or an area that has ended, or is archived, has no button: it no longer comes up for a look.
- Projects do not get the button. They get a look every week, in step 5 of the **Weekly review**.
- The date is kept as `reviewed:` in the note's settings block, as before, so both devices agree.

**"Looked at" everywhere.** You chose one word for one thing.

- In the **Weekly review**, **Mark reviewed** is now **I looked at it today**, and **Mark all reviewed** in step 5 is now **I looked at all of them**. As everywhere else, **I looked at it today** is grey when the note already says today, and a goal that has ended does not have it.
- The rows in the review now say "looked at", for example **Looked at 12 days ago** or **Never looked at**, the same words as the **Aspirations** list. Before, they said "reviewed". In steps 5 and 6 these words are now on the line under the name, with an eye, so a long name has room.
- In **Due for a look**, a note nobody has looked at yet now says **due now** on the right. Before, the row said "never reviewed" and "never looked at": the same thing twice.
- The flag **Review due** on a project or an area is now called **Due for a look**, like the part of the review it belongs to. On an area it now comes after a month, the area rhythm. Before, an area got it after a week, like a project, while the **Due for a look** part did not list it.
- Pressing **I looked at it today** on a note that already says today no longer saves the note again. Before, it moved the file's date, so the review's **No changes recently** could take it for a change.

**To try it:** open a goal and press **Never looked at** (or **Looked at …**) at the top, then **I looked at it today**. The button should say **Looked at today**. On the iPhone, also press and hold an aspiration in **Aspirations**: the menu should have **Open the note** and **I looked at it today**.

**An area shows its projects.** The second of three builds about areas. Before this build, an area note showed only its own text and tasks. You had to go to the **Projects** list to see which projects were in it.

- Open an area, for example Health. Above its text there is a new part.
- First, small pink bars: the tasks finished in each of the last eight weeks, in the area and in its projects. Beside them, for example, "14 tasks finished in 8 weeks · 2 this week". When no finished task carries a date, no bars are shown. When the last finished task is older than eight weeks, the bars are left out too, and one grey line says when it was, for example "last task finished about 3 months ago".
- Then **Projects in this area**: every project whose **In area…** names this area, in the order you arranged them in the **Projects** list.
- Each project shows its emoji, its name and what it needs, in the same words as in the **Projects** list: **Next:** and the next task, **All 3 finished** and **No next action**, or **No tasks yet**.
- "2 overdue" is red, and so is a deadline that has passed. A project on hold says **On hold**.
- Projects that are done, missed, dropped or archived are not listed. One line under the list says how many there are.
- Press a project to open it. To come back to the area, press ⌃⌘← on the Mac, or the back arrow on the iPhone.
- Right-click a project (press and hold on the iPhone) for **Serves**, **In area**, and the lines that change how it stands: **Set active**, **Mark done**, **Mark missed**, **Mark dropped** and **Put on hold**. They are the same lines as in the **Projects** list.
- **Add a project…** sits beside the heading. Press it, write the name, and press **Add project** or Return. The new project is already in this area. You stay on the area, and the new project is listed at once.
- Under the projects, each sub-area has one row, like "Yoga · 1 project · 3 open". You chose this: the projects of Yoga are listed on Yoga's own page, not on Health's, so each project is shown in one place. Press the row to open Yoga.
- Press **Projects in this area** to fold the list away, and press it again to bring it back. **Add a project…** stays beside the heading. The sub-areas fold away with the list.
- On the Mac the list is never taller than a short box. When there are many projects, scroll inside it. The text of the note keeps its room below.
- While notes are still coming from iCloud, an orange line under the heading says that more projects may appear. It stays on screen when the list is folded.

- **The Projects list.** The line above it no longer says "0 tasks finished in 8 weeks" when your last finished task is older than that. It then says when the last one was finished, in grey.

## Build 269 · 26 October 2026

**A project can say which area it is in.** The next of the eight ideas you chose, and the first of three builds about areas. Until now, only a drag on the **Map** could put a project in an area.

- Open a project. At the top there is a new button, **In area…**. Press it and pick an area, for example Health. The button then says **In Health**, in pink.
- A sub-area is listed after its own area, as **Health › Yoga**.
- **In no area** takes the project out again. **Open Health** goes to the area.
- The same list is on the right-click menu of a project in the **Projects** list (press and hold on the iPhone): **In area**.
- On the **New note** screen, a new project also has **In area…**. Its list has a field at the top: type a name and press **Add area** to make a new area. You stay on the **New note** screen, and the new area is chosen. If an area with that name is already there, that one is chosen and no second area is made.
- The area is kept in the project's settings block as `area: Health`, as before.
- **The Projects list does not change.** It stays grouped by aspiration.
- **The Map may move some boxes.** You chose that only **In area…** decides. A project that only mentions an area in its text, like `[[Health]]`, no longer sits under that area on the **Map**. Press **In area…** on the project to put it there again.
- If a project's `area:` line names an area that does not exist, the button shows the name in grey, and its list says **No area is called …**. Pick the right area to fix it.
- If the area it names has been archived, the button says **(archived)** after the name, and its list says so and offers to open it.
- While notes are still coming from iCloud, the button is orange, and its list says the area may still be coming from iCloud instead of **No area is called …**.
- Pressing the choice that already has the tick changes nothing in the note.

**A goal can make its own projects.** The second of three builds about goals. Before this build, you had to leave the goal, make a project, and then choose the goal in its **Serves…** button.

- Open a goal. Under the projects that serve it there is a new button, **Add a project…**.
- Press it, write the name, and press **Add project** or Return. **Cancel** makes nothing.
- The new project appears in the list at once, and it already serves the goal. You stay on the goal, so you can add the next one straight away. Press the new project to open it.
- On an aspiration the button is **Add a goal…**, and the box has **Add goal**. The new goal serves the aspiration. It has no target date yet: open it and press **Set a target date…**.
- An aspiration makes a goal, not a project. The work then goes under that goal, which is what gives it a date.
- When nothing serves a goal yet, the goal's note now says "Nothing serves this goal yet." with the button under it. Before, it asked you to type a `goal:` line into another note. An aspiration with nothing under it says "Nothing works towards this yet." with **Add a goal…**.
- If a project or goal with that name is already there, the box says so in orange and keeps your words. Change the name and press the button again.
- On the Mac the button is also on the goal's page in **Goals**, under its projects, and on an aspiration's page in **Aspirations**, under its goals. Inside an aspiration, a goal with no project yet has **Add a project…** under the orange line.
- On the iPhone the button is at the foot of the goal's note. **Add a goal…** is also under an aspiration when you open it in **Aspirations**.

**Finished projects, newest first.** The next of the eight ideas you chose. It uses the day a project ended, which PARAGON has written since build 262.

- Open **Projects** and press **Done** at the bottom. The project that ended last is now at the top.
- **Missed** and **Dropped** are in the same order: the newest at the top.
- Each box in these groups shows the day it ended in a small grey pill, for example **20 October**. A day in another year also shows the year.
- A project that ended before build 262 has no day. It sits at the bottom of its group, in your own order, and it has no pill. PARAGON does not guess a day.
- Two projects that ended on the same day keep your own order.
- The **Done** heading now also says how many of the projects in it ended this year, for example **Done 6 · 4 this year**. "This year" means since 1 January. A project you have archived has left the Projects list and is not counted.
- When none of them ended this year, the heading shows only the number of projects, never "0 this year".
- **Missed** and **Dropped** show no count for the year. A count of missed projects would feel like blame. They get the order and the day only.
- A finished project's box no longer shows the date of a task that is still open in it. The day it ended is the only date on the box, so the two cannot be mixed up.
- To change the day a project ended, open it and press the grey line under its header, as before.

**To try it:** mark one active project done. Then open **Projects**, press **Done**, and check that this project is at the top with today's date beside it. Only another project that also ended today can be above it. Check also that the heading says how many ended this year.

## Build 268 · 26 October 2026

**Done shows the last 12 weeks as small squares.** The second half of the Done idea.

- Open **Done**. Under the line with the counts there is a new part, **Last 12 weeks**, with one small square for each day.
- Each column is one week. Monday is at the top, and this week is the column on the right. The names of the months are above the columns.
- The stronger the colour of a square, the more tasks were done that day. A grey square means nothing was ticked off that day.
- A day whose note is still coming from iCloud has an empty square with an orange dashed edge, and it says so. It does not look like a day with nothing done.
- Some days have no square: the days still to come this week, and the days before the first day your notes show a task ticked off. For those days the notes cannot say how much was done.
- Today's square has a frame around it.
- Press a square, and the list below goes to that day. Only a day that is listed in **Done** can be pressed. A grey day with a line from **Close the day** can be pressed too, and takes you to that line.
- On the Mac, hold the pointer over a square to see the day and how many tasks were done.
- Press **Last 12 weeks** to fold the squares away, and press it again to bring them back. The iPhone and the Mac each remember this on their own.
- The squares are shown only when at least one finished task carries the day it was ticked off, the same as the line with the counts.

**A goal can change its own date and measure.** The first of three builds about goals. Before this build, nothing in PARAGON could write a goal's measure, and its target date could only be set when the goal was made.

- Open a goal. The top now says **Goal with a date** or **Aspiration**, not **Goals**.
- New buttons at the top of a goal: **Set a target date…** and **Set a measure…**. When they are set, they show the date and the measure instead, for example **Target 2027-08-15** and **Measure: All 440 km in 30 days**.
- Press **Set a target date…** to choose the day. Write it as 2027-08-15 or pick it in the calendar. **Clear** takes the date away.
- Press **Set a measure…** and write one line that says how you will know the goal is reached. Press **Set** or Return. **Clear** takes the measure away.
- A goal with a date now has **Serves…** at the top too, so you can choose its aspiration there.
- An aspiration has **Set a measure…** but no date button, because an aspiration has no date.
- On the Mac the same two buttons are also on the goal's page in **Goals**, under its name, and an aspiration's page in **Aspirations** has **Set a measure…**. There they are grey with a dashed line until you set them, and solid after.
- On the iPhone, **Set a measure…** is also under an aspiration when you open it in **Aspirations**.
- If the measure was changed on your other device while the box was open, **Set** writes nothing the first time. The box stays open with your words, and an orange line says what the measure is now. Press **Set** again to use your words.
- In the goal's note, the grey **Measure:** line further down is gone, because the button at the top shows the measure.
- A new date changes the **Weekly review** at once: "Past its target date" and "Due after its goal" use it.
- The **Serves…** list on a goal no longer offers the goal itself.

## Build 267 · 26 October 2026

**A clock on a plan block can now tick its task off.** The next of the eight ideas you chose.

- Start the focus timer on a block: with the small clock button on the **Now** line on **Today**, or with **Focus on this** on the block's menu in **Plan the day** (the **Plan** tab on the iPhone, **Time Blocks** on the Mac). Right-click the block on the Mac, press and hold it on the iPhone.
- Press stop. If exactly one open task has the same name as the block, you now see **Done, tick it off** and **Not done yet**, as for a task. **Done, tick it off** ticks that task in its note.
- This is usually the task the block was made from, for example by **Start the day**.
- Big and small letters and extra spaces do not matter, and `#next` is left out, as on the block itself. Another tag does matter: a block called "Write the offer" does not belong to the task "Write the offer #work".
- A task for a later day does not count: a task dated after the block's day, such as the next copy of a repeating task, or a task with no date in a later day's daily note. A task in an archived note does not count either.
- If no open task has the block's name, or two or more do, PARAGON cannot tell which one to tick. Then you see **Save the time**, as before.
- While notes are still coming from iCloud, PARAGON cannot be sure no other task has the same name, so the clock belongs to the block alone, and the answer is **Save the time**.
- The time is written under **Worked** with the block's name, as before. So **Planned and worked** in **Close the day** still shows the block and its work on one row.

**Done tells the story of each day.** The next of the eight ideas you chose. The row in the sidebar and in **Browse** is still called **Done**. Only the screen changes.

- **Done** now goes back 12 weeks, not 30 days: this week and the 11 weeks before it, each from Monday to Sunday.
- The line at the top says, for example, **6 done this week · 212 in 12 weeks**.
- Each day starts with a small card. First the day's name, for example **Today**, **Yesterday** or **Tuesday 14 October**.
- Under the name is a grey line: how many tasks you finished, and the time on the focus timer, for example **6 done · 2 h 40 min worked**. When you did not use the timer that day, no time is shown.
- Then the line you wrote that evening under **How was today?** in **Close the day**, beside the lilac moon.
- Then small labels for what the work went towards, each with how many tasks. For example a star and **Be strong and steady 3**. Tasks ticked in that day's own daily note share one label, **Daily note**. A weekly note keeps its own name, for example **Week 43, 19 Oct – 25 Oct 2026**.
- Under the card are the tasks, as before. Press one to open the note it came from.
- A day when you ticked nothing, but wrote a line in **Close the day** or used the focus timer, is now listed too. Its grey line says **Nothing ticked off**.
- If a day's own note is still coming from iCloud, its card says **Still coming from iCloud** in orange, the same words as step 7 of the **Weekly review**. On the iPhone an orange line at the top of **Done** also says that notes are still coming. When nothing is listed while notes are still coming, **Done** says so instead of saying there is nothing.
- **Done** opens faster. Before, it read every note 30 times each time the screen was drawn. Now it reads them once, and again only when a note changes.
- On the Mac, the right-hand column of **Done** now says **Press a task on the left to open the note it came from.** Before, it asked you to pick a day, which never did anything.

**A morning reminder for Start the day.** The other half of the idea that build 265 began. You chose a reminder every day.

- **Settings** has a new part, **Morning reminder**, above **Evening reminder**.
- Turn on **Remind me to start the day** and choose a time. It is 07:30 unless you change it.
- Each morning one notification comes: **Start the day**, "What matters most today? Pick it and put it in your plan."
- Press it and **Start the day** opens. On the iPhone the keyboard does not come up by itself, so you see the whole list first.
- It comes every day, at the weekend too, because your leisure tasks are in PARAGON as well.
- Under the time, Settings says when the next one comes, for example **Next reminder: tomorrow at 07:30**.
- **Send one in 10 seconds** under **Morning reminder** lets you try it now. Press that notification and **Start the day** opens.
- The **Evening reminder** works as before, with its own switch, time and test button.
- Both reminders use the same permission. If you have already allowed notifications for the evening reminder, nothing is asked. If notifications are turned off, each part whose switch is on says so in orange.
- The iPhone and the Mac each have their own switches and times.
- **If another screen is open when you press a reminder**, for example **New Note**, nothing is closed and nothing you typed is lost. **Start the day** or **Close the day** opens as soon as you close that screen. Before, the open screen was closed at once.
- **A small fix for the evening reminder**: if **Close the day** is already open when you press it, it now stays open with your words in it. Before, it closed and opened again empty.
- If you press **Send one in 10 seconds** and then press the notification within a few seconds, Settings now says it was delivered. Before, it could say it was not.
- On the Mac, if the main PARAGON window is closed when you press a reminder, the screen opens when you next open the main window. The Settings, Help and **Plan the day** windows do not open it.

**To try it:** on the iPhone and on the Mac, press **Send one in 10 seconds** under **Morning reminder**, then press the notification: **Start the day** should open. Then do the same under **Evening reminder**: **Close the day** should open.

## Build 266 · 26 October 2026

**Today says what you are doing now, and what comes next.** The next of the eight ideas you
chose. You chose the word **Then** and two lines.

- On a day with a plan, there are two new short lines on **Today**, under the date.
- The first line starts with **Now** and names the plan block you are in, for example **Now 09:30 – 11:00 Write the offer**.
- On the right of that line is a small orange button with a clock. Press it and the focus timer starts on that block. The bar appears at the bottom, as usual. On the Mac, hold the pointer over the button and its name appears.
- While the focus timer runs on that block, a small dot is shown in place of the button: orange while the clock runs, grey while it is paused.
- The second line is grey and starts with **Then**: the next block and when it starts, for example **Then 11:00 Call Anna**. It has no button.
- The lines change by themselves when a block starts or ends. When nothing is on now, before the first block or between two blocks, only the **Then** line is shown.
- When the day has no plan, or the last block is over, nothing is shown, and **Today** is as short as before.
- Only plan blocks are shown here. Your calendar events are under **Calendar**, further down on **Today**.

**The Weekly review is short again.** From your test of builds 263 and 264: the review had about 50 lines, and you could not tell which week step 7 was about.

- Every part under the summary now folds: **Due for a look**, steps 1 to 8, and **Projects with no goal**.
- The first time you open **Weekly review**, every part is folded. You see the summary at the top and one short heading for each part.
- Press a heading to open that part. Press it again to fold it. PARAGON remembers what you opened. The iPhone and the Mac each remember this on their own.
- A folded heading still says how much is inside. "2. Reschedule or drop overdue tasks · 3" means three overdue tasks. A part with nothing in it shows no number, never a 0. Steps 7 and 8 have no number: there is no list in them to work through.
- Under the summary there is one button for all parts: **Open all** while any part is folded, **Close all** when every part is open.
- **Mark all reviewed** in step 5 is shown when step 5 is open.
- **Step 7 now names its week.** On Monday and Tuesday the heading says **7. Look back at last week**. From Wednesday it says **7. Look back at this week**. When you press **‹** to go further back, it says the week's number, for example **7. Look back at week 41**.
- The line at the top, "tasks finished in the last 7 days", is not about step 7's week. It always counts today and the six days before it.

## Build 265 · 26 October 2026

**Start the day shows more of your morning.** The next of the eight ideas you chose. The morning
reminder, the other half of this idea, comes in a later build.

- Press the orange cup on **Today**. **Start the day** now has three new things at the top.
- **Last evening you wrote**: the line you wrote yesterday in **Close the day**, under **How was today?**. If you wrote nothing, this part is not shown.
- **This week:** and your goal for the week, in gold. It is the same line as on **Today**. If no goal is written for this week, the line is not shown. You write the goal on **Calendar › Week**.
- If last evening's note or this week's note is still coming from iCloud, an orange line says so, instead of showing nothing.
- **Today's calendar events**, with the number of events, and one short line for each event. Press the heading to fold the events away. The number stays in the heading. Press it again to open them. The iPhone and the Mac each remember this on their own.
- Below these three things the screen is the same as before: **Add an action for today**, then **Overdue**, **Due today** and **Next actions**.
- On the iPhone, drag the list down to put the keyboard away.
- If you press **Done** in **Close the day** after midnight, the line is kept in the new day's note. The next morning, **Start the day** then shows nothing under **Last evening you wrote**.

## Build 264 · 21 October 2026

**The Weekly review ends by looking forward.** The third of the eight ideas, and the second half
of the review.

- **A new step 8 under step 7: Write the goal for the week.** It asks for the week you are about
  to work in: on Monday and Tuesday the week you are in, from Wednesday next week. The heading
  says which one.
- It is **the same box as at the top of Calendar › Week**. Press it, write one line, and press
  Return or **Done**. The goal then shows on **Today** during that week.
- Pressing **‹** in step 7 to look at an older week does not move step 8.
- The box on **Calendar › Week** now names the week it shows: **Goal for next week**, **Goal for
  last week** or **Goal for week 45**, and it asks "What is next week about?" and so on. Before,
  it said "this week" for every week.
- While a week's note is still coming from iCloud, the goal box says so in orange and waits.
- If the goal was changed on your other device while you were typing, PARAGON does not write
  over it. It tells you what the goal now says and keeps your words in the box. Press **Done**
  again to use yours.

## Build 263 · 21 October 2026

**The Weekly review looks back at the week.** The second of the eight ideas you chose.

- **A new step 7, Look back at the week**, at the foot of the **Weekly review**. Everything in
  it comes from your own notes.
- **The week's goal**, the one you wrote in **Calendar › Week**, or a grey dashed box when none
  was written.
- **Seven days, Monday to Sunday**, each with a green bar for the tasks you finished that day.
  A day with none shows a dash, not a zero. A day still to come shows nothing.
- **Your evening lines.** What you wrote under **How was today?** in **Close the day** is shown
  here again, one line per day. Press a line to open that day's note.
- **The time on the focus timer**, the **projects that ended** in the week, and **what it
  served**: the goals and areas the week's work went towards.
- **On Monday and Tuesday it shows the week that has just ended**, from Wednesday the week you
  are in. **‹** and **›** move one week at a time.
- If notes are still coming from iCloud, a day may show a small cloud, and an orange line says
  the numbers may still grow. If the week's own note has not arrived, the goal box says so.
- Tasks ticked in the days' own notes are counted together as one row, **Daily notes**, under
  **What it served**.
- **A small fix at the top of the review**: "tasks finished in the last 7 days" counted eight
  days. It now counts today and the six days before it. A project's row says "done in 7 days"
  instead of "done this week", because it counts back from today and not from Monday.

## Build 262 · 21 October 2026

**A finished project remembers the day it ended.** The first of the eight ideas you chose.

- When you mark a project **Done**, **Missed** or **Dropped**, PARAGON writes the day into the
  project's settings block as `ended: 2026-10-21`.
- Under the coloured band at the top of the project, one grey line says when and how:
  **Done on 21 October · after 41 days · 17 tasks finished**. "After 41 days" counts from the
  day the project was made.
- **Press the line to change the day**, for example when you mark a project done a few days
  late.
- Changing **Done** to **Missed** keeps the day. **Set active** or **Put on hold** takes the
  day away again, because the project is not over.
- **A project you marked done before this build has no day**, and PARAGON does not guess one.
  It shows **Set the day it ended…** instead, in a dashed grey frame. Press it if you remember
  the day.
- Goals get the same `ended:` line when you mark them, ready for later builds.
- Pressing the status a note already has no longer saves the note again.

## Build 261 · 20 October 2026

**PARAGON no longer waits for iCloud while it starts.** This is the fix for the crash at start
on the iPhone.

- **Why it crashed, most likely:** when PARAGON started, it waited for iCloud to send notes
  that had changed on the Mac. If that took too long, iOS stopped the app. The second start
  worked because the notes had arrived by then. Apple has no report of it, so this is the best
  explanation, not a proof.
- **Now PARAGON opens at once** with the notes that are on the iPhone and fetches the rest in
  the background, the Inbox and today's note first. They appear by themselves.
- **While notes are still coming**, a short orange line says how many, at the top of **Today**
  on the iPhone and at the foot of the sidebar on the Mac, with **Ask iCloud again**.
- If the Inbox note itself has not arrived, the Inbox says **Still coming from iCloud** instead
  of **Inbox zero**.
- **These wait until every note is here**, and say so: the Reminders sync and its rehearsal,
  renaming or removing a tag everywhere, renaming a note, and restoring a backup. The widget
  keeps its last complete picture until then.
- **Close the day** stays open with your words in it if they cannot be saved yet. A line
  already written on your other device is kept, and your words go below it. The goal for the
  week and **Plan the day** also keep what you typed until it can be saved.
- A restore never writes over a note that is not on this device.
- A capture aimed at a note that is still coming is kept and filed later. It is no longer put
  in the Inbox instead.
- The daily backup now runs a few seconds after start, not during it.

## Build 260 · 20 October 2026

**3 min and 5 min for small tasks.**

- The **time?** button and **How long** on a task now also offer **3 min** and **5 min**.
- **Plan the day**: a very short block is drawn one line tall, which is taller than its time.
  Before, the next block was drawn over it. Now short blocks that would cover each other sit
  side by side.

## Build 259 · 20 October 2026

**Planned and worked in Close the day.** The last part of PARAGON Time and Focus.

- **Close the day** has a new small table at the bottom, **Planned and worked**, with three
  columns: **Task**, **Planned** and **Worked**. **All of today** adds them up.
- **Planned** is the length of the block in **Plan the day**. For a task you worked on without
  a block, it is the task's own time, such as **45 min**.
- **Worked** is what the focus timer wrote under **Worked** in today's note.
- A time worked that is longer than planned is orange and bold. A dash means there is nothing
  to show.
- A timer that is not stopped yet is not in the table. A line under it says so, and its time is
  added when you stop it.

## Build 258 · 20 October 2026

**Two fixes from your test of build 257, and one more that I found myself.**

- **On the iPhone, the focus bar shows at once.** In your test it only came after you changed
  screen. The bar steps aside while the keyboard is up, and after adding a task the keyboard was
  still there for the **Add a task…** field. Starting a clock now puts the keyboard away, so the
  bar can be seen straight away.
- **On the Mac, a paused clock can be seen in the menu bar.** The grey dot had the same colour
  as the menu bar, as you thought. While the clock is paused, a pause sign (two small bars)
  now takes the dot's place. The menu bar draws it in the same colour as the time beside it, so
  it is always as easy to see as the time. Hold the pointer over it and it says "Paused".
- **The paused dot on the bar that shows the task and the time**, on the iPhone and on the Mac,
  could not be seen either: it was almost the same colour as the bar. It now has the colour of
  the bar's own words, a little faded, so it can be seen in light mode and in dark mode.
- Next: **Planned and worked** in **Close the day**.

## Build 257 · 20 October 2026

**The notification when the planned time is up, and the clock in the Mac menu bar.** Part 3
of PARAGON Time and Focus, second step.

- **One notification when the time is up.** When the task has a time, such as **45 min**, or
  the clock runs on a block from **Plan the day**, a notification comes when you have worked
  that long: "The time you planned, 45 min, is up. The clock keeps running until you stop it."
  It comes once, with the ordinary notification sound, and also when PARAGON is closed.
- **Paused time does not count.** A pause moves the notification later. Going on after the time
  is up brings no second notification.
- It is the same permission as the evening reminder. If you have already answered that
  question, nothing is asked, and if the evening reminder reaches you, this notification will
  too.
- **On the Mac, the time shows in the menu bar**, on the right among the small icons there: a
  small orange dot and the time, for example "● 23:14". The dot is grey while the clock is
  paused. Hold ⌘ and drag it to put it next to the clock; it stays there. Click it for
  **Pause** (or **Go on**), **Stop…** and **Show PARAGON**. After **Stop…** it stays, grey,
  until you answer the question.
- With **Use task times** off, a task's hidden time is not used: no notification, and no
  "of 45 min" on the bar.
- Next: **Planned and worked** in **Close the day**.

## Build 256 · 20 October 2026

**The focus timer**, part 3 of PARAGON Time and Focus.

- **Start it** with **Focus on this**: at the bottom of the list the **time?** button on a task
  opens, first on a task's right-click menu (press and hold on the iPhone), and on a block in
  **Plan the day**.
- **A bar** shows the task and the time, for example "23:14 of 45 min". On the iPhone it sits
  above the tabs on every screen; on the Mac at the foot of the window. The round button with
  two bars pauses the clock (press it again to go on), and the one with a square stops it.
- **The clock keeps going when PARAGON is closed.** Open the app again and the time is right.
- **When you stop**, one question: **Done, tick it off** or **Not done yet**. Either way the time
  goes into today's daily note under a new heading, **Worked**, one line per stretch between
  pauses, for example `- 08:02-08:54 Write the offer for the shed`. **Don't save the time** is
  there for a clock that was left running by mistake.
- A stretch under half a minute writes nothing. Starting a new clock while one runs stops the
  first one and writes its time down.
- **Focus on this** is not offered in **Start the day**, **Close the day**, the Mac's separate
  **Plan the day** window, or on a task in a work note.
- Next: the notification when the planned time is up, and the time in the Mac menu bar. Then
  **Planned and worked** in **Close the day**.

## Build 255 · 20 October 2026

**Small weekly bars in the Projects list**, so you can see which projects are moving.

- **Each project's box** has eight small green bars: the tasks you finished in each of the
  last eight weeks, with this week on the right. A week with nothing finished is a short grey
  line.
- Beside the bars, one line. While a project is moving it says how much, for example
  "6 finished in 8 weeks". When nothing has been finished for two weeks, it says since when,
  for example "last task finished about a month ago". A line that does not fit goes on to a
  second line instead of being cut.
- **At the top of the list**, one line for all projects together, for example "14 tasks
  finished in 8 weeks · 2 this week", with bars for the whole list. When a project has a date
  that has passed, or a deadline after its goal's target date, the same line says "⚠ 1 needs a
  look" in orange.
- A week is Monday to Sunday, the same weeks as your weekly notes. A task counts on the day in
  its `@done(…)` mark, so a task ticked in PARAGON or in Apple Reminders counts. Subtasks count
  too. A project where no finished task has a date shows no bars at all.

## Build 254 · 20 October 2026

**Your own emoji on each project.**

- Open a project and press **Emoji…** at the top, right after **Projects**. A small list opens
  with 24 emoji in four rows: **Make and build**, **Apps and screens**, **Body and sport**, and
  **Home, boat and travel**. Press one, and it shows in the project's tile in the **Projects**
  list, in a green frame.
- **Or type any emoji** takes any other one. On the Mac, Control-Command-Space shows every
  emoji there is. Once an emoji is set, the button shows it; press it to pick another one or
  to choose **Remove emoji**.
- The emoji is kept in the note as `emoji: 🎒`, so it shows on the iPhone too.

**Four fixes to the Projects list from build 253**, found by a second check of the code:

- **A Mac left open overnight** showed yesterday's late marks until some note changed: a red
  date on a box, but no "1 overdue" beside it and no orange ⚠ on the heading. The list now
  looks again within a few seconds of midnight.
- **Dragging a project while a search is shown** could move the wrong project and change the
  order of projects you had not touched. Dragging is now off while a search is shown.
- **A ticked task with an open subtask under it** made the box say "All 3 finished" and "No
  next action". The box now names the open subtask as the next thing, and so do the Goals and
  Aspirations screens and **Plan**, so all of them give the same answer. A subtask under a
  task you called off (`- [-]`) is not counted.
- **Not linked to an aspiration**: the note under the group now also says what to do when a
  goal name could not be found (right-click the project › **Serves**).

## Build 253 · 19 October 2026

**The Projects list is grouped, and each project is a box that says what it needs.**

- **Groups.** Each project sits under the aspiration it works towards, with a gold band and the
  star. A project that serves a goal with a date lands under that goal's aspiration. Then come
  **Not linked to an aspiration** (the goal has no aspiration yet) and **Projects with no
  goal**. At the bottom: **Done**, **Missed** and **Dropped**, folded, with the number in each.
  Press a heading to fold the group or open it again.
- **Boxes.** Each project is a box with a green tile, its name on up to two lines, and one line
  that says what it needs:
  - **Next:** and the task to do next — the one marked `#next`, or else the first open task;
  - **All 5 finished** and a grey **No next action**, when every task is ticked but the project
    is still active;
  - **No tasks yet**.
- **Small pills** under it: the goal it serves (left out when the heading already says it),
  the next task's time and date, **On hold**, the deadline, and the first two tags.
- **Red** is only for a date that has passed: an overdue task or a passed deadline. **Due
  after its goal** is orange. When a group holds a project like that, its heading shows an
  orange ⚠ and how many.
- **Right-click a project** (press and hold on the iPhone) for four new lines: **Mark done**,
  **Mark missed**, **Mark dropped** and **Put on hold**, and **Set active** to bring one back.
  Before, this was only possible inside the note or in the weekly review.
- **The sidebar's number beside Projects** now counts only the projects still running.
- **Your own order stays.** Drag a project up or down inside its group. It never leaves the
  group, and the projects in the other groups keep their places.
- A search in Projects still shows the plain list, as before.

## Build 252 · 16 October 2026

**Two Mac crashes in a note are fixed.** Both happened on the morning of 16 October, three
minutes apart, and both were in the text of a note.

- **⌘Z after leaving a note.** Undo kept your typing in one list for the whole window, and
  that list stayed after the note was closed. When you had opened another note, ⌘Z tried to
  undo typing in a note that was no longer there, and PARAGON stopped. Now every note has its
  own undo. ⌘Z undoes what you typed in the note you are in, and nothing else. When anything
  other than your typing changes the note while it is open — your other device, **Settings
  block**, a tick or a new task in the task box, a button at the top of the note, or a title
  picked from the `[[` list — its undo starts again from that point.
- **Undo right after typing is saved correctly.** If you pressed ⌘Z within about half a
  second of typing, the save that was still waiting wrote the words you had just undone into
  the file, although the screen no longer showed them. A letter typed and deleted quickly did
  the same. The waiting save is now dropped when the text is back to what the file holds.
- **The grey word suggestions while you type.** On the Mac, macOS can show the next words in
  grey after the cursor. To do that it puts the words into the text itself and waits for Tab
  or the next key. If PARAGON changed the size of the note screen at that moment, for example
  when the autosave put a new task line in the list above the text, the text and its layout
  no longer agreed and PARAGON stopped. The grey suggestions are now switched off in notes and
  templates, and so is the grey answer the Mac can show after a sum such as "120+35=". Spelling
  is still checked and underlined as before.
- **A half-typed accent is left alone.** When you type ´ and then e to get é, the ´ waits in
  the text until the letter is finished. PARAGON no longer restyles the text during that
  moment.
- **Less work while you type.** PARAGON used to restyle the whole note every time anything
  on the screen changed, even when the text had not changed. Now it restyles only when the
  text or the note's colour really changed. The note looks the same.

## Build 251 · 6 October 2026

**A goal for the week.** The second of the three ideas from Sunsama.

- **Calendar › Week** has a new box at the top: **Goal for this week**. Press it, write one
  line, for example "The garden before winter", and press Return or **Done**. The box turns
  gold. Save an empty line to take the goal away.
- **Today** shows the goal in one line under the date: **This week:** and your line. When no
  goal is written, nothing is shown.
- The goal is kept in the week's note as `focus: …`, so it is in your notes like everything
  else and you can also write it there.
- The seven day cells on **Week** now show the task times added up under the number, for
  example **2 h 30**. It is grey, also on a long day: you keep leisure tasks here too, so a
  full day is not a warning.

## Build 250 · 6 October 2026

**A note is no longer cut off in a narrow Mac window.** The line at the top of a note holds
the kind, the name, **Status**, **Serves…**, **Deadline**, **Tags** and the Reminders list. On
a project that line was wider than the note's column when the window was narrow, and the Mac
then cut off both edges of the whole note, including the **time?** buttons on the right. The
line now continues on a second row when there is not enough room, so the note always fits.
A very long note name is shortened with "…" in the middle.

## Build 249 · 5 October 2026

**Start the day uses the task times.**

- **It asks for the time first.** Press **Pick** on a task that has no time, and the time
  choices open on that button. Choosing a time also picks the task.
- **It adds up what you picked.** At the bottom of the screen: how much you picked, how much
  free time is left before your working day ends, and whether it fits. Your calendar events
  and the blocks already in your plan are left out of the free time.
- **The working day is not a wall.** You keep your leisure tasks here too. When the picks go
  past the end of the working day, the line says so in grey, for example "45 min goes past
  16:00, into the evening". Only when the picks do not fit before midnight does it turn orange.
- **Each block is as long as its task.** **Plan** makes a 15-minute block for a 15-minute
  task, not one hour. A task with no time still gets one hour. If a long task does not fit,
  the shorter ones after it are still placed.
- **Settings › Tasks › Working day ends** sets the time. It starts at 16:00.

## Build 248 · 5 October 2026

**A task can say how long it takes.** The first of the three ideas from Sunsama. On the right
of every task row there is a small button. It says **time?** while the task has no time, with
a dashed border. Press it and choose: 10 min, 15 min, 30 min, 45 min, 1 h, 1 h 30, 2 h or
3 h. The button then shows the time, for example **45 min**. Choose **No time** to take it
away.

- In the note the time is written on the task line as `~45m`, `~1h` or `~1h30m`, the same way
  a date is written as `>2026-10-06`. You can also type it there yourself.
- The task menu (right-click on the Mac, long press on the iPhone) has the same choices under
  **How long**.
- The time is not sent to Reminders. The reminder keeps the task's name only.
- **Settings › Tasks › Use task times** turns it all off. Then no task shows a time and nothing
  asks for one. Times already in your notes stay there.

Next build: **Start the day** adds up the times you pick, asks for a time when a task has
none, and says whether it all fits before 16:00.

## Build 247 · 2 October 2026

**Start the day and Close the day are symbols only**, your wish: the orange cup and the lilac
moon, with no words beside them, on the Mac as well as the iPhone. Hold the pointer over one
on the Mac and its name appears.

## Build 246 · 2 October 2026

**The settings block at the top of a note can be folded away.** Your wish. Above the text
there is now a line, **Settings block**. Press it and the lines between the two `---` are
hidden while you write; the line then says **Settings block hidden**. Press it again to bring
them back. Nothing in the file changes, and the choice holds for every note until you change
it.

Two small things for the evening reminder, from a read-through of the code:

- If a reminder is pressed while another screen is already open in front, that screen is
  closed first and **Close the day** opens a moment later.
- Settings asks the iPhone or the Mac about notifications once when it opens, not once for
  every row.

## Build 245 · 1 October 2026

**The moon on Close the day is filled**, your wish, so the lilac shows as clearly as the
orange cup on **Start the day**. The **Close the day** screen uses the same filled moon.

## Build 244 · 1 October 2026

**Send one in 10 seconds now answers.** You pressed it on the iPhone and nothing at all
happened, not even on the button. Now:

- The button is greyed out while the test is running.
- Below it, it says **Sent. It should appear at 13:52:10.**
- 15 seconds later it says whether the iPhone or the Mac really delivered it, or why it could
  not be sent.

## Build 243 · 1 October 2026

**Settings now shows whether the evening reminder will really come.** You set it to 13:10 and
nothing appeared. Before this build, Settings looked the same whether a reminder was planned
or not.

- Under the time it now says **Next reminder: today at 13:10** (or tomorrow). That line is
  read back from the Mac or the iPhone itself, so it shows what is really planned.
- If nothing can come, it says why, in orange: notifications are turned off, they are set to
  **None**, or PARAGON was never allowed to send them. In the last case there is an
  **Allow notifications** button.
- **Send one in 10 seconds** sends the reminder once, straight away, so you can test it
  without waiting.

## Build 242 · 1 October 2026

**Two repairs found by reading the last builds again during the night.** You may not have met
either of them yet.

- **The evening reminder.** If PARAGON was already open when you pressed the reminder, nothing
  happened. The next press then opened **Close the day** for the one before. This came in with
  build 238. Now one press opens **Close the day** at once, every time.
- **Typing in a note after ticking a task.** Tick a task in a note and untick it again, then
  type in the note: the note could briefly save the task as ticked. Now the note always shows
  what is really in the file before you type.

## Build 241 · 30 September 2026

**New colours for the morning and the evening.** Your wish.

- **Start the day** is now orange, with a filled cup and a stronger border, so it stands out
  at the top of **Today**. The **Start the day** screen uses the same orange.
- **Close the day** is now dark lilac. The **Close the day** screen uses the same colour.

## Build 240 · 30 September 2026

**Pick and First are now on the left, and larger.** You pressed the round circle to pick two
actions, and they were marked done. That was my design fault: the circle came first on each
row, and **Pick** was far away on the right.

- In **Start the day**, **Pick** is now the first thing on each row, before the circle. It is
  larger, and **Pick** and **Picked** have the same width, so the row does not jump.
- In **Close the day**, **First** is moved the same way.
- The line above each list now says to press **Pick** (or **First**) on the left.
- The circle still marks a task as done, as everywhere else in PARAGON. To undo it, press it
  again on the **Done** screen.

**Letters no longer get lost while you type in a note.** PARAGON saves a note a moment after
you stop typing. If you started typing again at that exact moment, the last few letters could
disappear. The automatic test on the iPhone found this twice. It is fixed.

## Build 239 · 30 September 2026

**Clearer headings in Close the day.** Your wish. The part about tomorrow now has two headings:

- **Tomorrow's calendar events · Thu 1 Oct** above tomorrow's events.
- **Waiting for tomorrow** above the actions with the **First** buttons.

## Build 238 · 30 September 2026

**Four small repairs to the new morning and evening screens.** I found them by reading the new
code again carefully. You may not have met any of them yet.

- On the Mac, **Close the day** could open by itself after you pressed the evening reminder once
  and later closed and reopened the window. It now opens once for each press.
- In **Start the day**, ticking off a repeating task could move a **Picked** mark onto the wrong
  task in the same note. Picks now stay with their own task.
- In **Start the day**, an action typed with another date (for example `>2026-10-05`) now says,
  in orange under the field, that it went to the Inbox but not into today's list. Before, that
  message was hidden behind the sheet on the iPhone.
- On the two days a year when the clocks change (the next one is 25 October), **Start the day**
  could place a block one hour wrong, on top of a meeting. That is fixed.
- **Start the day** now reads today's calendar fresh when it opens.
- In **Settings › Evening reminder**, turning the switch on and quickly off again no longer leaves
  a reminder behind.

## Build 237 · 30 September 2026

**Close the day: what you did today is now at the bottom.** Your wish. The page now starts with
what you act on: **Did not happen**, then **Tomorrow**, then **How was today?**. **What you did
today** follows at the foot of the page.

## Build 236 · 30 September 2026

**Close the day is fuller.** Your choices: one page, the counts and what they went towards,
and **First** only marks an action for the morning.

- **What you did today**: how many tasks you finished, and what they went towards, for example
  "★ Healthy body · 2 tasks" or "Bathroom renovation · 1 task".
- **Did not happen**: each task now has **Day…** beside **Tomorrow**, to move it to any date.
- **Tomorrow**: tomorrow's calendar events and what is waiting for tomorrow. Press **First**
  beside the ones that should come first.
- In the morning, **Start the day** shows those at the top, under **Marked first last evening**.
- The marks are kept in your vault, so a mark made on the iPhone in the evening is also on the
  Mac in the morning.

## Build 235 · 30 September 2026

**Add new actions while you start the day.** Your idea: the morning, with coffee and a fresh
mind, is when new things come up.

- At the top of **Start the day** there is now a field, **Add an action for today**, with a
  **+** beside it.
- Type what came to mind and press **+** (or Return). It goes to the Inbox, dated today.
- It appears in the list at once, under **Due today**, and it is already **Picked**.
- The field stays ready, so you can add the next one straight away.
- If you type your own date, for example `>2026-10-02`, that date is kept. The action is saved
  to the Inbox, but it is not shown in today's list.

## Build 234 · 30 September 2026

**An evening reminder to close the day.**

- In **Settings**, there is a new part called **Evening reminder**. Turn on **Remind me to close
  the day** and choose a time. It starts at 21:00.
- At that time each day, PARAGON sends one notification. Press it, and **Close the day** opens.
- The first time you turn it on, the iPhone or the Mac asks if PARAGON may send notifications.
  Press **Allow**. If notifications are off, **Settings** says so in orange and tells you where
  to turn them on.
- It works on the iPhone and on the Mac. Each one has its own switch and time.

## Build 233 · 30 September 2026

**Start the day.** The morning partner of **Close the day**.

- On **Today**, beside the date, there is a new button with a cup: **Start the day**. On the
  iPhone the two buttons show only their pictures, because the words do not fit beside the date.
- It shows what is overdue, what is due today, and your next actions.
- Press **Pick** beside the two or three that matter most. Then press the button at the bottom,
  for example **Plan 2 actions**.
- Each one becomes a one-hour block in today's plan, in the free time left today. It is never
  put before the time it is now, or on top of a block or a calendar event you already have.
- An action that is already in today's plan says **In the plan at 10:00** instead of **Pick**.

## Build 232 · 30 September 2026

**The crash when moving between tabs is fixed. Your choice: the normal iPhone tab bar.**

- Apple sent me two of your crash reports. Both stopped inside the iPhone's top bar. The five
  tabs were laid side by side so you could swipe between them, each with its own top bar, and
  iOS sometimes lost track of which title belonged to which bar.
- The tabs now use Apple's own tab bar. They look almost the same and are in the same order,
  and **Inbox** still shows its number.
- You change tab by pressing it. Swiping sideways between tabs is gone.

## Build 231 · 29 September 2026

**Save is no longer hidden by the keyboard.** Your report from build 230: on the iPhone, the
keyboard covered **Save** and **Cancel** on the capture screen.

- The field you type in stays at the top, and **Save** and **Cancel** stay just above the
  keyboard.
- The rows of buttons in between (**Today**, **Tomorrow**, **Date…**, where the line goes, and
  **A task** / **A note**) now scroll when there is not enough room for all of them.
- Drag those rows down to put the keyboard away.

## Build 230 · 29 September 2026

**A + on Today, like the other tabs.** Your idea.

- The button at the top left of **Today** is now the same **+** as on **Plan**, **Actions** and
  **Inbox**.
- On **Today** it opens the **New note** screen with **Capture** already chosen, so a quick
  line is still one press away. The other kinds are at the top of the same screen.
- On the Mac, the **+** on **Today** starts on **Capture** too. ⇧⌘N still opens Quick capture
  directly.

## Build 229 · 29 September 2026

**A likely cause of the two iPhone crashes, fixed.** Both crashes came right after **Quick
capture** closed and you moved to another tab.

- On the iPhone, the **Plan**, **Actions** and **Inbox** pages are kept ready side by side so
  you can swipe between them. Until now, each of the three drew "whatever screen is current"
  rather than its own. So every change of tab rebuilt all three pages into the same screen at
  once — three copies of **Plan**, or three Inbox lists sharing one selection.
- Now each page always shows its own screen. The same goes for a screen opened from **Browse**.
- You should see no difference, except perhaps smoother switching between tabs.

This is the most likely cause, but it is not proven. If PARAGON crashes again, press **Share**
in the crash window. I can now read Apple's report directly.

## Build 228 · 29 September 2026

**Words in PARAGON.** Your idea: a place that explains the app's own words.

- A new page in Help lists 58 words — *Aspiration*, *Goal*, *Plan block*, *Next action*,
  *Looking back* and the rest — each with one or two plain sentences.
- They are in groups: what you aim for, your notes, how a note stands, tasks, planning your day
  and week, getting things in, looking after the whole, tools, and behind the scenes.
- The search field at the top finds a word. **Open all** shows the whole list.
- **On the Mac:** **Help › Words in PARAGON**, or the **Words** button at the top of the Help
  window. **Settings** also has a **Words in PARAGON** button under **Help**.
- **On the iPhone:** **Settings**, then **Words in PARAGON** under **Help**.

## Build 227 · 28 September 2026

**On the iPhone, the actions sit above the hours now.** You were right: on **Plan** the
**Actions** list was still at the very bottom, below the evening, so an action could not be
dragged onto an hour.

- At the top of **Plan**, above the hours, the day's actions are shown as small dashed tiles —
  the same tiles as **To place** on the week screen, which you tested and which drag well.
- They stay in place while the hours scroll under them. **Scroll to the hour, hold a tile, and
  drag it onto that hour under Time blocks.** It becomes a one-hour block there.
- Six tiles are shown; the heading says how many more there are.
- The full **Actions** list stays at the foot of the page, for ticking tasks off and for the
  **+** button.

The Mac is unchanged: there the actions already have their own column beside the hours.

## Build 226 · 28 September 2026

**Two faults on the Plan screen, from your screenshot.** Both were mine.

- **The day's name fits again.** Build 225 added the **Week** button to the top row, and that
  left too little room: on the iPhone the name was squeezed to "Mon-day…" and the count under
  it to "no block…". Now, when everything does not fit on one row, the name takes a line of its
  own and the buttons go on the line below.
- **Short events no longer print on top of each other.** An event of 25 or 40 minutes was drawn
  with two lines of text, which is taller than its own place on the hours — so "Swim 40" was
  written across the next event. A short event or block is now one line: its start time and
  its name. Nothing can spill out of its box any more.

Also written into the manual: on the iPhone the **Actions** list is below the hours, so use the
**+** beside an action to put it on the plan, rather than dragging it up the page.

## Build 225 · 24 September 2026

**Plan the week.** The last of the four you picked, and you chose this shape from the drawing.

A week screen was already in the app — **Calendar**, then **Week** — with all seven days and
what is due on each. What it could not do was show the week at once, or give you anything to
spread from. Both are there now:

- **To place**, at the top: every open task that has no date yet, next actions first, as dashed
  tiles. It shows the first twelve and says how many more there are, and it is not drawn at all
  when nothing is waiting.
- **A row of seven cells** under it, one per day, each with the number of tasks due on it.
  Today's cell is marked.

**Drag a tile onto a cell** and the task gets that day. You can still drop on a day's heading
further down, and drag a task from one day to another.

**A quicker way in**: the **Week** button at the top of the **Plan** screen. There is no new row
in the sidebar and no new tab — the screen already existed, and a second door into one room is
what we have avoided elsewhere.

A task written inside a daily note is never in the tray. It is already on that day by being
written there, and it is listed under that day below.

## Build 224 · 24 September 2026

**The two overdue buttons are icons now.** Your ask, from the iPhone.

They were **Move to today** and **Move to tomorrow** in words, which took two lines on the phone
and pushed the list down. They are now two small buttons: a **sun** for today, a **sunrise** for
tomorrow.

They are the same two pictures the Inbox already uses for those dates, so there is nothing new
to learn. The words are still there for VoiceOver, and on the Mac they appear when you rest the
pointer on a button.

## Build 223 · 24 September 2026

**Close the day.** Your ask, and you picked this shape from the drawing.

There is a **Close the day** button at the top of **Today**, beside the date. It opens one
screen that you work down and finish:

- **What you finished today**, as a number. The **Done** screen already lists the names, so they
  are not listed twice here.
- **What did not happen**: everything still open that was due today or earlier. Each line has a
  **Tomorrow** button, and there is a **Move all to tomorrow** button under them. The lines are
  real tasks — tick one off if you did it after all.
- **How was today?** One line, if you feel like it.

Your line goes into today's daily note under a heading called **Looking back**:

```
## Looking back

Good morning, slow afternoon. The saddle can wait.
```

It is ordinary text. Nothing reads it, nothing counts it, and it never turns into a task. You
can write it, change it, or clear it — clearing it takes the heading away too, so the note is
left as it was.

**Done** saves that line. **Cancel** does not. The tick boxes and the **Tomorrow** buttons have
already saved when you press them, so they do not wait for **Done**.

Tasks with no date are not in the list. A task that was never promised to today did not fail to
happen.

## Build 222 · 24 September 2026

**Drag an action onto an hour in Plan.** Your ask.

On the **Plan** screen, pick up a row in the **Actions** column and drop it on an hour in the
**Time blocks** lane. It becomes a block of one hour at that hour, named after the task.

Nothing is asked first, because the drag is finished when you let go. Drag the grip at the foot
of the block to make it longer or shorter, drag the block itself to move it, right-click it to
remove it.

It makes a **plan block**, not a Time Block in Apple Calendar. Those stay two different things,
as they have since build 147: a plan block is a `TB:` line in that day's daily note and never
leaves PARAGON. If you want one block in Apple Calendar as well, right-click it and tick
**In Apple Calendar**, exactly as before.

The **Calendar** lane beside it takes no drops. It shows what is already booked and the app
never writes there on its own.

The task itself does not change. A block says when you mean to do the work; the task keeps its
own tick box in the **Actions** column.

## Build 221 · 24 September 2026

**Move every overdue task in one press.** Your ask.

The **Overdue** heading on **Today** now carries two buttons: **Move to today** and **Move to
tomorrow**. One press gives every task in that list the new date. Before this you had to set a
date on each task on its own.

Nothing is deleted and nothing is asked first. A date is not a loss — every task is still
there, and you can move them again. A short message at the foot of the screen says how many
moved, so nothing happens in silence. If a note cannot be written the app says so and names how
many, rather than leaving you to notice.

## Build 220 · 23 September 2026

**The date is back on Today, as a short grey line.** You picked this shape.

It sits under the title and above **CALENDAR**, in small grey text: *Wednesday, 23 September*.
It is about a third of the height of the row that build 219 removed, because it is no longer a
row in the list at all — a row has a smallest height whatever is written in it, so a small line
has to sit outside the list.

The count of what is due did not come back. The **Due today** section names those tasks a few
lines further down.

## Build 219 · 22 September 2026

**The date row is gone from Today.** Your ask.

It was a whole row saying "Tuesday, 22 September" and how many tasks were due. The title at
the top of the screen already says **Today**, and the **Due today** section below names the
same tasks, so the row was repeating what the screen already told you.

The date itself came back one build later, as a short grey line — see build 220.

## Build 218 · 22 September 2026

**The Mac does it too.** Your ask, one line after build 217.

The Inbox list on the Mac no longer paints a colour over the line you picked. The line you are
on keeps its ordinary colours and the other lines fade, exactly as on the phone.

The arrow keys still move down the list, and the right-hand column still follows the line you
are on — the fading is what shows you which one that is.

## Build 217 · 22 September 2026

**The line you are on stays normal; the other lines step back.** Your idea, and it is the
better one.

Until now the Inbox marked the line you had picked by painting a grey block over it. That is
the wrong way round: the line you are reading is the one that should look normal.

On the phone there is no grey block any more. The line you pick keeps its ordinary colours,
and the other lines are faded. The four buttons under your line are on the ordinary
background too.

The Mac keeps the selection colour it has always had, because there the right-hand column
belongs to the selected line and every other list in the app marks a selection the same way.
Say the word if you want the Mac to fade the other lines as well.

## Build 216 · 22 September 2026

**The grey no longer sits behind the four buttons.** Your screenshot.

On the phone the line you pick gets a grey background — that is the list saying which line is
chosen. The four buttons were drawn inside that same grey block, so the two buttons that are
not set were grey on grey and almost impossible to see.

The buttons now sit on the ordinary background, just under the line. The grey marks the line
and nothing else.

## Build 215 · 22 September 2026

**The four buttons on an Inbox line are a quadrant.** Your ask, and you picked shapes B and C.

They used to be four small grey symbols crowded at the right of every line, with a tooltip on
the Mac and nothing at all on the phone. Now they are four proper buttons in a square, each
with a word under its symbol: **Today**, **Tomorrow**, **Pick a date** and **File it**.

Only the line you have picked shows them, so the list itself stays short.

- On the **Mac** they are in the right-hand **File it** column, under the line you are sorting
  and above the places it can go. Everything about one line is now in one column.
- On the **phone** there is no right-hand column, so the line you tap opens up and shows them
  full width. Every other line stays one short row.

The button for the date a line already has is filled in and outlined in orange, so the four
buttons also tell you where the line stands. The others are grey with a dashed outline — the
same language the app uses everywhere for on and off.

**File it** holds what the old **⋯** menu held: move to a project or an area, turn into a
note, block time, take the date off, delete. Right-click a line on the Mac, or hold it on the
phone, for the same menu with **Rename…** on it.

## Build 214 · 22 September 2026

**"Create today's note" is a small button now.** Your ask. It used to be a whole row of its
own, as wide as the screen, for something you press once a day.

It now sits at the right of a short heading that says **TODAY'S NOTE**, and it says one word:
**Create** while there is no note for today, **Open** once there is. The tasks from today's
note that have no date still sit under it, as before.

## Build 213 · 22 September 2026

**The Calendar events on Today are really shorter now.** Build 212 made the text smaller and
the rows stayed exactly as tall, which is what you saw.

The reason: a list decides how tall a row is, not the text inside it. Every row gets a minimum
height — about the size of a comfortable finger target — plus padding above and below. The rows
were already at that floor, so smaller text changed nothing.

All the events now sit in **one** row together instead of one row each, so that padding is paid
once rather than once per event, and the spacing between them is set by the app. Each event
still opens in Calendar on a double tap, and still has its menu.

## Build 212 · 22 September 2026

**The Calendar part of Today takes much less room.** Your ask.

- Each event is now **one line**: the time, the name, and the place after it, in smaller type.
  It used to put the place on a second line under the name, which made the section about twice
  as tall as it needed to be.
- **Press the word Calendar in that heading to fold the events away.** The number beside it
  still says how many there are, so nothing goes missing quietly. Press it again to bring them
  back. The phone and the Mac remember this separately.

**The Calendar screen and the daily note are unchanged** — they keep the roomy rows, because
those screens are about the day itself.

## Build 211 · 20 September 2026

**Two more checks that run on every push.** Nothing in the app looks different.

- **The filter on All actions is tested.** A test ticks **Overdue**, checks that the list
  really empties and that the screen says *No action matches* rather than *Nothing open*, then
  presses **Clear** and checks the action comes back. Those boxes decide what you do **not**
  see, so a tick that quietly did nothing would be invisible until you missed something.
- **The swipe between the phone's five tabs is tested.** The tab bar was rebuilt in build 183
  so that a swipe works, and until now nothing had ever swiped it.

**Also:** the tab bar now says out loud which tab you are on, which VoiceOver should have been
told all along.

## Build 210 · 20 September 2026

**Fourth try, and now we know the whole shape of the problem.**

Build 209 got the furthest. Xcode read the shared folder permission for the first time — and
then refused to build, because Apple requires a signing document for that permission which can
only be fetched in a way that would use up the certificates on your account. That door is shut.

So this build stops asking Xcode to do it. The app is built as it always was, and then the
permissions are written into it afterwards, by hand, with the throwaway certificate. Apple
still signs the app properly for the App Store after that, exactly as before.

**What to check once this is installed on the iPhone:** PARAGON → **Settings** → **Widget** →
the line **Shared folder**. We want it to say **Found**.

**Nothing in the app itself changed.** Build 205's fold headings are in this build too.

## Build 209 · 20 September 2026

Build 208's new step stopped on a small technical fault of its own — the wrong version of a
tool was used to make the throwaway certificate, and macOS could not read it. One line. Build
208 reached the Mac; this is the same change with that line fixed.

**Nothing in the app itself changed.** Build 205's fold headings are in this build too.

## Build 208 · 20 September 2026

**Third try at the iPhone's shared folder, and this time we know exactly what is wrong.**

Build 207 added a check that reads the permissions out of the app before Apple ever sees it.
It answered in one line: the iPhone app is built with **no permissions inside it at all**. So
Apple was never removing the shared folder — it was never there. That also explains why your
developer portal was already correct.

The reason: Xcode only writes an app's permissions while it is signing it, and the iPhone app
was built without signing. Two ways round that have now been refused — the method the Mac uses
is not allowed for the iPhone, and leaving the signature empty changes nothing.

So this build gives the machine that makes your app a throwaway certificate of its own, purely
so that step runs. Apple is not asked for anything, nothing is registered in your account, and
the certificate is destroyed when the build finishes. Apple still signs the app properly
afterwards, exactly as before.

**Correction to build 207's note**, which said the iPhone app was "now built in a way that
writes its permissions into it". It was not. The log proved otherwise.

**Nothing in the app itself changed.** Build 205's fold headings are in this build too.

## Build 207 · 20 September 2026

**Second try at the iPhone's shared folder.** Build 206 changed how the iPhone app is built.
Apple refused it: the method I copied from the Mac build is not allowed for the iPhone at all,
so the iPhone half of build 206 never finished. The Mac half did, so build 206 exists for the
Mac only.

This build uses a different method with the same purpose: the iPhone app is now built in a way
that writes its permissions into it, while still asking Apple for nothing during the build.

The build log now also lists the permission files inside the app, so we can see the answer even
when the app carries no signature yet. Before this, the log could only say "not signed" and
tell us nothing.

**Nothing in the app itself changed.** Build 205's fold headings are in this build too.

## Build 206 · 20 September 2026

**The iPhone app never carried the shared folder, and it was our build, not your Apple
account.** On 15 September I asked you to switch on **App Groups** in the Apple developer
portal. Your screenshot today showed it was already switched on and had been all along, so
that was the wrong answer.

The real cause: the iPhone app was built with signing switched off. That step is the one that
writes the app's permissions into it, so the permission to use the shared folder was never
written. The Mac app was built a different way, which is why the Mac widget has always worked
and the iPhone one never has. The iPhone build now does the same thing as the Mac build.

**What this should fix on the iPhone, once this build is installed:**
- **Share › PARAGON** from another app should reach the Inbox. Until now it wrote to a folder
  the app could not see, and said nothing.
- The **iPhone widget** should be able to read your notes.

**Settings › Widget** will say whether it worked: **Shared folder: Found** is the answer we
want.

Nothing else changed. Build 205's changes are in this build too.

## Build 205 · 20 September 2026

**Press the words to open a box, not just the small triangle.** In a note, **Tasks** and
**Linked notes** each have a heading that folds open. Until now only the tiny triangle at the
left worked, so pressing the name did nothing. The whole heading is a button now. The arrow
still turns to show whether the box is open or closed.

**Hide finished** beside the **Tasks** heading is still its own button, and works as before.

**Behind the scenes: the oldest fault in this app can now be tested.** Builds 30 and 34 were
about the window growing past its own edge, so the columns looked pushed up under the toolbar.
Opening **Linked notes** was what set it off. The screen tests could never press that box open,
because the triangle was too small to hit. Now that the name is a button, a test presses it on
every push, opens **Help › Copy Diagnostics** and reads the report: if the window ever
overflows again, the build turns red before it reaches you.

## Build 204 · 20 September 2026

**The Serves goal list is sorted now.** You asked whether the options were nested correctly.
They were not: the list was every goal note in the order the vault happened to hold them, with
aspirations and goals with a date mixed together. On a project it now has two headings —
**GOALS WITH A DATE** first, because that is what a project delivers, then **ASPIRATIONS**.
Each is in the same order as its own screen in the sidebar.

**A goal you have finished is no longer offered.** Goals marked **Done**, **Missed** or
**Dropped** were still in the list as something new work could serve. They are gone from it.

**You can now make either kind from here.** The list lets you pick an aspiration, so it now
lets you make one: under the name field there are two buttons, **Add goal** and **Add
aspiration**. Pressing Return still makes the kind the list is for — a goal with a date on a
project. On a goal or an area there is one button, since only aspirations are offered there.

**The line under the field was cut off.** It read "Made without a target date; set one on…"
because it shared a row with the button. It has its own line now and says the whole sentence.

**The list is wider and a long name wraps.** "Be open, curious and flexible…" was cut; it can
use two lines now.

**Each goal keeps its own colour in the list** — the deeper gold for an aspiration, the lighter
gold for a goal with a date, the same as everywhere else.

## Build 203 · 20 September 2026

**Make a goal, or an aspiration, without leaving the New note screen.** Your ask. Press
**Serves a goal…** on a new project and the list now has a field at the top: type a name, press
Return, and the goal is made and chosen in one go. No more cancelling the project, making the
goal, and starting again.

**Which kind it makes is already decided by the chip you pressed**, so you are never asked a
second question:

- On a **project**, **Serves a goal…** makes a goal with a date. It is made without the date —
  set the target on the goal itself when you know it. The line under the field says so.
- On a **goal** or an **area**, **Serves an aspiration…** makes an aspiration. An aspiration
  has no date, so there is nothing else to fill in.

**The chip no longer disappears when the list is empty.** Before, a vault with no goals yet
showed no **Serves a goal…** button at all — which is exactly when you most want to make one.

**A new aspiration now opens in Aspirations.** It opened in **Goals** before, beside a list that
did not contain it. Left over from build 199, when the one row became two.

This build also carries everything in build 202.

## Build 202 · 20 September 2026

**Two things in the New note screen's pop-up lists, both from your screenshot.**

**The small yellow label no longer covers the buttons.** Hovering a chip made macOS show its
name beside the pointer, and because those chips sit just above the bottom of the screen, the
label landed on top of **Cancel** and **Create** and cut both words in half. While the list is
open that label also said nothing new — the list already has the same word as its heading. It
now appears only while the list is closed.

**The gold line under the first row is gone.** That was not ours: macOS gives the first button
in a pop-up list the keyboard focus as soon as it opens and draws a ring around it in the
accent colour you chose in System Settings, which is orange. It looked like a second choice
arguing with the blue tick beside it. The same thing caused the yellow square around the Inbox
in build 197.

Both fixes reach every pop-up list of this kind: the **Template**, **Serves a goal** and date
chips on the New note screen, and the tag list wherever it opens — the note header, the New
note screen and **Quick capture**.

## Build 201 · 18 September 2026

**The rest of the screens.** Build 200 fixed the lists you had in front of you. You asked
whether the whole app had been checked, and it had not: four more places could go orange on
orange when a row was selected.

- The **sidebar** itself. Each row's little coloured symbol.
- **Weekly review**, both kinds of row: the projects and areas, and the aspirations and goals.
- The results in **Search Everywhere**.

Every list in the app that lets you select a row has now been gone through, one by one.

## Build 200 · 18 September 2026

**A selected row can be read again.** You picked an aspiration and its warning line vanished:
orange writing on an orange background. The colour behind a selected row is the accent colour
you chose in macOS System Settings, and yours is orange, so the two were the same colour.

Every coloured word inside a row that can be selected now steps aside while that row is
selected, and takes its own colour back the moment you pick another one. The rows that were
affected: the aspirations, the goals, every note list, the task lists, and the Inbox.

The coloured badge at the left of a row and the progress bar keep their colours. They are
shapes, not writing, and a bar that changed colour when you clicked it would look like it was
saying something about the goal.

## Build 199 · 18 September 2026

**Aspirations have a room of their own.** There are now two rows in the sidebar where there
was one.

**Aspirations** is the screen you already knew: your aspirations listed, and picking one draws
everything working towards it. **Goals** is new: **every goal that has a target date, in one
list, without choosing anything first**. Before this, the row named Goals listed the
aspirations, so a goal only appeared once you had picked the aspiration above it — and a goal
that served no aspiration was hard to find at all.

The Goals list has three groups:

- **Needs a look** — the goals the weekly review has something to say about: past their target
  date, nothing serving them, no next action. It is where to start, not a fault list.
- **By date** — the rest, soonest first.
- **Done**, **Missed** and **Dropped** — closed, with the count on the heading.

Each row carries its target date and how long is left, its measure, its bar, and a **Give it an
aspiration** button when nothing holds it. Right-click a row (press and hold on the iPhone) for
the same choices.

**The per cent is gone from an aspiration.** Your screenshot showed one reading **100% · 3
goals · 2 goals need attention**, which cannot all be true: the figure was the average of the
goals under it, and goals with no project yet count as nothing to measure. More than that, you
never finish an aspiration, so a per cent on one is a promise the idea does not make. In its
place each aspiration says **when you last looked at it** — "Looked at 12 days ago", or "Never
looked at". Every goal under it keeps its own bar, where the number is true.

**One list, not two.** The old **Nothing serves these yet** group is gone. An aspiration with
nothing under it says so on its own row instead, which is the same news without a box around
it.

**A sixth button on the New note screen.** It is **Aspiration**, **Goal**, **Project**,
**Area**, **Resource**, **Capture**. The "What kind of goal" chip is gone: the button at the
top now says which kind you are making, and the star and the target sit side by side where the
difference is easiest to see.

**Nothing in your vault was moved or rewritten.** Both kinds are still goal notes, and the line
that tells them apart is `horizon:`, exactly as before.

## Build 198 · 18 September 2026

**All actions can be narrowed with tick boxes.** The screen used to have one row of four
choices — All, With a date, No date, Next actions — and it could only answer one of them at a
time. Now there are tick boxes in three rows: **When** (Overdue, Today, Next 7 days, Later, No
date), **Mark** (Next action, Important) and **Tags**, listing the tags your open actions
actually carry. Boxes in the same row mean "any of these". Boxes in different rows are all
required together, so you can ask for overdue **and** important.

Nothing the old row could ask has been lost: "With a date" is the four dated boxes together.

The heading counts what is shown, for example **12 of 48**. **Clear** unticks everything. The
button beside it folds the boxes away, and while they are folded the line under the heading
says what is ticked, so the list is never narrowed without telling you. When the boxes rule
everything out, the screen says how many open actions there are and which boxes hid them.

## Build 197 · 18 September 2026

**No more thick ring around the Inbox at launch.** On the Mac, the Inbox column takes the
keyboard focus when the app opens, so that the single keys work on its lines (arrows, t, m, d).
A focused view on the Mac is drawn with a ring in your Mac's accent colour, and that ring sat
around the whole Inbox until you clicked somewhere else. The keys still work; the ring is gone.
The Calendar had the same ring and loses it too.

## Build 196 · 16 September 2026

**All seven checks now run on the Mac as well as on the simulated iPhone.** The build machine
opens a project note on the Mac and types into it, clicks a line in the Inbox, makes a project
from the New note screen, saves a Quick capture and finds it in the Inbox, and clicks a box on
the Map. Nothing changes in the app.

Later the same day, four checks that only the Mac can answer: the three columns are still
inside the window after a note is opened (the "window scramble" of builds 30 and 34), ⌘N opens
the New note screen, ⇧⌘N opens Quick capture, and ⌃⌘← goes back to the note that was open
before. Nothing changes in the app.

## Build 195 · 16 September 2026

**The build machine now presses the Mac app too.** Until now every screen check ran on a
simulated iPhone. A second check starts PARAGON on the Mac itself, opens the vault, and clicks
every row in the sidebar. The faults that cost the most days earlier this month were Mac
faults — the Inbox list that could not be clicked, the Map boxes that swallowed clicks — and
nothing had ever pressed them there.

Two checks on the Mac today; the other five come across next. Nothing changes in the app.

## Build 194 · 15 September 2026

**One more check on the build machine, nothing new to see.** The simulated iPhone now opens the
Map from Browse, taps a box, and checks that the box's note opens. That is the fault from build
85 — boxes that swallowed every click — pressed on every push from now on.

## Build 193 · 15 September 2026

**One more check on the build machine, nothing new to see.** The simulated iPhone now presses
the Quick capture button on Today, types a line, presses **Save**, and then finds that line
waiting in the Inbox. The fastest path through the app is pressed on every push.

## Build 192 · 15 September 2026

**One more check on the build machine, nothing new to see.** The simulated iPhone now opens the
New note screen from the Projects list, presses **Project**, types a name, presses **Create**,
and checks that the new note opens with that name in it. The screen you asked for in build 185
is now pressed on every push.

## Build 191 · 15 September 2026

**Two more checks on the build machine, and one small fix.**

The machine now also opens a project note on the simulated iPhone and types into it, and picks
a line in the Inbox by tapping it. Those are the two faults that cost the most days earlier this
month, and until now nothing could catch them before they reached you.

The fix: the small sheet that appears when you follow a `[[link]]` to a note that does not
exist yet had the same two blue words at the bottom that the New note screen had before build
186. It now has the same proper **Cancel** and **Create** buttons, and it no longer asks for
more width than the phone has.

## Build 190 · 15 September 2026

**Nothing changes in the app.** This build is a check, not a feature, so there is nothing for
you to look at.

Until now the build machine only checked that PARAGON *compiles*. It never opened a screen. That
is why the faults that cost us the most days all went past it with a green light: the Inbox where
no line could be clicked, the map boxes that swallowed every click, and the phone note that
needed a long press before it would take a letter.

From this build the machine starts an iPhone simulator on every push, opens PARAGON with a small
made-up vault, and presses the tabs. If a screen draws nothing, or the app stops, the build turns
red before it can reach you. It is two checks today; more will be added as we go.

## Build 189 · 15 September 2026

**An aspiration has its own colour now: a deeper gold.** You picked it from a drawing. A goal
with a date keeps the gold it has always had, so the two are told apart by colour as well as by
the star and the target.

It is the same colour everywhere at once — the Goals list, the chain, the Map, the weekly
review, the note header, every **Serves…** chip, the New note screen and the review rhythm in
Settings. One symbol in two colours on some screens and not others is a fault this app has
already paid for twice.

**The sidebar row named Goals keeps the plain gold**, and so does the colour over the note
column. That row is the whole family, not one half of it — the same reason it carries the
target and not the star.

On the New note screen the **Goal** button changes colour as you choose: deeper gold with a
star while **Aspiration** is picked, plain gold with a target once it has a date.

## Build 188 · 15 September 2026

**The Capture screen has the same tag list.** You found it: *"The tags work on everything
except Capture."* The **#tag…** button used to write a bare `#` and leave you to remember the
word. It now opens the very same list as the New note screen and a note's header — every tag
you have, with a tick on the ones you picked and a number saying how much of your vault carries
it.

The tags go into the words as `#travel`, which is how a task carries a tag, so the chips under
the field read them straight back. Picking tags moves them to the end of the line; the date and
the `!` marks stay where you put them.

## Build 187 · 15 September 2026

**The New note screen has a Tags chip, and it shows every tag you already have.** Your words:
*"It's not always too easy to know what tags I have defined, and I don't want two tags the same
meaning, but slightly different names."*

Press **Tags…** and you get the whole list, with a tick on the ones you have picked. Beside each
tag is **how much of your vault carries it** — a number, or "not used yet". That is what makes a
near-duplicate show itself: if you see **#travel 24** and **#travelling 1**, you know which one
you meant. There is also a field at the top for a tag that does not exist yet.

**It is the same list the tag button in a note's header opens**, so the two can never offer you
different tags.

A tag you type is tidied the same way everywhere: a `#` and any spaces become hyphens, so
`Claude #Productivity` is stored as `Claude-Productivity`. That rule moved into the tested part
of the app, where it belongs.

## Build 186 · 15 September 2026

**Cancel and Create are proper buttons on the iPhone now.** They were two blue words in the
bottom corner. **Create** is a full-width button in the colour of the kind you picked — gold
for a goal, green for a project — and it is grey until the name field has something in it. It
is the same shape as **Save** on the capture screen. **Cancel** sits beside it with room around
it, so neither is a small target.

The screen also starts at the top now instead of floating in the middle.

On the Mac the two buttons stay where a Mac sheet keeps them, bottom right, and Create is
filled in the same colour. Return still creates and Escape still cancels.

## Build 185 · 15 September 2026

**The New note screen is rebuilt.** You called the old one a very sad entry page, and you were
right: two blue words at the bottom with no labels at all.

**Five buttons across the top: Goal, Project, Area, Resource, Capture.** The name field is under
them, with the cursor already in it. The button you press decides everything below it.

**Capture is now in the same screen.** Press it and the lower half becomes the quick capture
screen — the same one as ever, with the chips that read your line back. So one screen answers
"I want to put something into PARAGON", whether the thought is a project or a line you must not
forget. Quick capture on its own is unchanged: ⇧⌘N, the menu bar, the button on Today, and the
share sheet from other apps.

**The settings are chips now, not rows of menus.** Press a chip to change it. A chip you have
set is filled in its own colour with a solid line around it; a chip you have not set is grey
with a dashed line — the same two states the app uses everywhere else. What you get:

- **A goal** asks which kind it is (Aspiration, Long term, This year), and then for a target
  date and the aspiration it serves. The date is picked the same way as a project deadline:
  write it as 2031-12-01, or use the calendar.
- **A project** asks which goal it delivers.
- **An area** asks which area it is part of, and — new — which aspiration it serves. That was
  missing here before; you had to open the note afterwards to set it.
- **Everything** asks which **Template** to start from, when there is more than one.

The Goal button shows the star while **Aspiration** is chosen and the target while a date is,
so the difference between the two is on screen at the moment you choose.

**The word on the capture button is Save.** It said "Caught it" for a moment after saving, and
you asked for plain words. The line under it now says "3 saved today."

## Build 184 · 15 September 2026

**The swipe looks like cards now.** There is a small gap between the screens, so while one
slides past the other you see two edges moving rather than one sheet. Your word for it was
carousel.

What it does not do is show a slice of the next screen while nothing is moving. That needs
replacing Apple's page view with our own scrolling, and then every screen's top bar would sit
inside a scrolling area instead of its own — the part of the phone layout this app has had the
most trouble with. Say the word and I will do it, but I would rather not spend that risk on a
look.

## Build 183 · 15 September 2026

**Five tabs on the iPhone, and you can swipe between all of them.** You asked for the swipe to
work on every screen, not only in Time Blocks, and chose this shape.

The bar now reads **Today · Plan · Actions · Inbox · Browse**. **Plan** is Plan the day and
**Actions** is All actions — the two screens you reach for most, out of Browse and into the bar.
Swipe sideways anywhere to move between them, or press a tab as before.

**Quick capture is now the button at the top left of Today.** It lost its place in the bar to
Plan and Actions. Everything else about capture is unchanged: the share sheet from other apps,
and ⇧⌘N on the Mac.

Time Blocks and All actions have left the Browse list, since they are tabs now. The two-page
swipe of build 181 is gone with them — the tabs do that job, everywhere.

The Mac and the iPad are untouched.

## Build 182 · 15 September 2026

**The line for now is no longer red.** Your reason was the right one: in PARAGON red means
overdue or dangerous, and a line that only says what the time is should not look like a
warning. It is a soft **slate blue** now, and a little thicker so it still reads.

The colour is its own, not borrowed. Purple is the Calendar lane drawn right beside it, orange
is your blocks, pink Areas, green Projects, blue Resources, teal the review, gold Goals, grey
the Archive. The time of day is none of those, so it has a colour of its own.

If you would rather have another one, name it and it is one line to change.

## Build 181 · 15 September 2026

**Two pages on the iPhone, swiped between.** **Plan the day** and **All actions** are now one
screen with two pages. Swipe right to left for one, left to right for the other. Two small dots
at the foot show which page you are on.

Both rows lead there and open where you pressed: **Time Blocks** opens on the plan, **All
actions** opens on the actions.

This is a proper pager, not a gesture of our own, for one reason: on the iPhone a drag from the
**left edge** is Apple's own *go back*. If PARAGON took that gesture, going back from a note
would stop working. A pager leaves the edge alone.

Nothing changed on the Mac.

## Build 180 · 15 September 2026

**A line for where we are in the day.** Your ask, and the planner was the one day view without
it. **Plan the day** now draws the red line and dot across both lanes at the current time, the
way a calendar app does, and it moves on its own every minute. It is drawn only on today, and
only while the time is inside the hours the planner shows.

The Calendar section's day already had such a line. Both now draw the same one, so they cannot
end up looking different from each other.

## Build 179 · 15 September 2026

**A way back to your folder.** You found this on the iPhone: PARAGON showed the welcome screen
with **Choose a vault folder…**, as though the app had never been set up, and there was no way
back into it. That is also why the widget on that phone stayed empty — with no vault open, the
app writes nothing for it to read.

Three different situations used to look exactly the same on that screen: a real first run, a
vault closed by mistake, and a folder PARAGON knew about but could not open. Now:

- **The screen says which one it is.** If PARAGON cannot open the folder it used last, it says
  so in orange, and names the likely reasons — renamed, moved, or not yet down from iCloud.
- **There is a way back.** The first button is **Open <your folder> again**. Choosing a
  different folder is still there, underneath, as the second choice.
- **Closing a vault no longer throws the way home away.** PARAGON keeps a pointer to the last
  folder even after you close it, purely so that button can exist.

**The small widget kept its own explanation.** On the small size the message filled the whole
card and pushed the little grey line off the bottom — the very line that says what is wrong.
The small size now uses short messages and the grey line always keeps its place.

## Build 178 · 15 September 2026

**The widget on the Mac.** You said you use the widget on the Mac only, and that explains the
blank box: **PARAGON had no Mac widget at all**. The PARAGON widget the Mac offered you was
your iPhone's widget, handed over by iPhone Mirroring — the feature Apple does not provide in
your part of the world. It could never have drawn anything.

PARAGON now has its own Mac widget, built from the Mac app, with nothing coming from the phone.
Click the date and time in the menu bar, scroll to the bottom of Notification Centre, click
**Edit Widgets**, search for **PARAGON**. Right-clicking the desktop and choosing **Edit
Widgets** puts it on the desktop instead.

Both widgets are the same two: **Today's actions** and **What is waiting**. Each is fed by the
app on that machine, so the Mac widget follows PARAGON on the Mac.

**Settings › Widget** is now on the Mac as well, with the same three answers and the same
**Write it again now** button.

## Build 177 · 15 September 2026

**A widget that cannot be silent.** Your widget came up as a blank box, and nothing anywhere
could say why. Three different faults looked exactly the same from the outside, and one of the
three — the widget being unable to reach the small file the app writes for it — cannot be mended
by opening the app, which was the only advice the widget could give.

**Every widget now carries one small grey line at the bottom**, for example **PARAGON 177 ·
written 09:41**. If that line is on screen, the widget itself is running, and the line says what
it found: *written 09:41*, *nothing written yet*, or *shared folder missing*. If there is still
no line at all, the widget is not running, and that is mine to fix in the build.

**Settings › Widget** answers the same question from the app's side: shared folder found or not,
when the summary was last written, how many actions are in it, and a **Write it again now**
button.

The build now also lists every part it ships, so a widget quietly left out of the app can never
again look the same as a clean build.

## Build 176 · 15 September 2026

**Telling an aspiration from a goal.** You said you sometimes have trouble with it, and asked
whether the star could be made to stand out more. Three changes, and the star stays gold.

**The star is filled now.** A filled shape carries a colour far better than an outline — the
same thing the New note button taught us in build 156, where most of the "pop" turned out to be
the fill rather than the shape.

**The dated one is called "Goal with a date".** The word *Goal* on its own was the ambiguous
one: an aspiration is also a kind of goal, so plain "Goal" asked you to hold both meanings at
once. Wherever the two appear together — the Goals screen header, the Weekly review's step 4,
the Map legend — it now says **Goal with a date**, and the name carries the rule.

On a Map box it still says just **Goal**, because the target date is printed right beside it
and saying both would be saying the same thing twice.

**The rule is on screen where the two sit side by side.** One short line under each heading:

- Aspirations — *What you are becoming. No date.*
- Goals with a date — *What you will have done, by a date.*

That is the whole difference. Read it a few times and you should stop needing it, which is the
point of putting it there rather than in the manual.

## Build 175 · 15 September 2026

Everything you asked for in the field test of 170 to 173.

**The Map: every box says what it is.** Build 170 named the two kinds of goal and left an area
reading "2 open" and a project "5 open · due 2031-12-01" — which say how much work is in them
but never what they are. Now the second line begins with **Aspiration**, **Goal**, **Project**,
**Area** or **Resource**.

**The Map legend: symbols, not coloured dots.** The boxes carry symbols and four of the six
legend entries were plain dots, so the legend did not explain the thing it sits under. Every
entry is now the icon the box itself draws.

**The Weekly review: six steps, each saying what to do.** You said 1 and 2 were good because
they name the action. So do the rest now:

3. Read the aspirations again
4. Check the goals are on course
5. Give every project a next action
6. Look over the areas

**Aspirations and goals are two steps, not one.** You asked whether they could be separated,
and they should be: they are different questions asked at different speeds — a goal every three
months, an aspiration every six.

**Due for a look says you can right-click a row.** The line under the heading now names
**Mark reviewed** instead of leaving you to find it.

**The review rhythm is set in words, not in days.** Every week, every month, every 3 months,
every 6 months, every year. The old counter moved 30 days at a time, so from a year it could
never reach six months at all — which is exactly what you asked for.

**An aspiration is now every 6 months** out of the box, as you asked. If your own vault still
says a year, one press on **Every 6 months** under **Settings › Review rhythm** changes it.

**A line under the saved searches**, so they no longer run straight into the tick boxes.

## Build 174 · 15 September 2026

**Two widgets for the iPhone.** The last of the five.

Press and hold the Home Screen, press **+**, search for **PARAGON**.

- **Today's actions** — everything due today or earlier, then your next actions, each with the
  note it lives in and what it serves: the goal in gold, the area in pink. Three sizes.
- **What is waiting** — due today, overdue, waiting in the Inbox, due for a look. A zero is
  grey; a number that wants you is in its own colour.

Tapping either opens PARAGON.

**Open PARAGON once after you add a widget.** The widget cannot open your vault — only the app
is allowed to — so instead the app writes a short summary for it every time it reloads, and the
widget reads that. Until the app has run once there is nothing to read, and the widget says so
rather than sitting empty.

It also tells you which kind of quiet it is showing: **"Nothing since you last opened PARAGON"**
when the summary is from an earlier day, and **"Nothing due, nothing waiting"** when the list is
genuinely empty. Yesterday's work is never drawn as though it were this morning's.

Nothing is written back from the widget, and nothing leaves the phone.

## Build 173 · 14 September 2026

**Saved searches.** The last thing on the roadmap you stopped in build 157.

**Saving one.** Set up the search, then press the **bookmark** button beside the field. A name
is offered already — the query in the same plain words the line under the tick boxes uses.

**Running one.** They appear as chips under the field, on the Mac and the phone. Press one and
it runs. The one you are in is filled with a solid border; the others are grey with a dashed
one, the same two states as every other button in the app. The heading **Saved searches** folds
them away.

**Changing one.** Right-click a chip for **Rename…** and **Delete**. Saving again under a name
you already used changes that one rather than making a second row with the same name, and a
name another saved search has is refused.

**What is saved is the search, not the results**, so it answers for your vault as it is today.
It is only text, so you can change any box after running one.

They live in `.ams-para/searches.json` inside the vault: they travel between the Mac and the
iPhone through iCloud, and they are in your backups. They are not notes, so they never turn up
in Today, the Map, the review or Apple Reminders.

## Build 172 · 14 September 2026

**A review rhythm for every level of the chain.** This is the last piece of the Aspiration
Chain you brought me, and the one real gap that was left.

Until now the app asked about one thing: a project you had not marked reviewed for a week.
A goal could sit untouched for two years and never be mentioned.

Now each level has its own rhythm, because they do not change at the same speed:

- an **aspiration** every 365 days
- a **goal with a date** every 90 days
- a **project** every 7 days
- an **area** every 30 days

**Due for a look** is a new section at the top of the Weekly review, listing everything whose
rhythm has come round. Each row says which level it is, when you last looked at it, and how far
past the rhythm it is. Press a row to open the note with the review still beside it;
right-click for **Mark reviewed**.

A note nobody has ever marked reviewed says **never looked at**, and is always at the top. That
is deliberately not written as a number of days — it is a different thing from "looked at a
very long time ago".

Work that is over is never asked about: a project you dropped, a goal you missed, anything
archived.

**Settings › Review rhythm** sets all four, each with one line saying why it is what it is. The
project number is the setting the review has always had, moved here — one number for it, never
two. Nothing else in your settings is touched.

Nothing new is written into your notes. It all reads the `reviewed:` line **Mark reviewed** has
always written.

## Build 171 · 14 September 2026

**The Weekly review, brought up to date.** It was the second-oldest screen in the app.

- **The top of the screen is a summary, not a table.** It was five rows of a name and a bare
  number, where a zero looked exactly like a fault. Now: today's date, one line saying how many
  tasks you finished in the last seven days, then one orange capsule for each thing that wants
  looking at. **When nothing does, one green capsule says so** — a row of zeroes reads as if
  the app had failed to count.
- **The steps are numbered 1 to 5 and always on screen**, even when empty. They used to appear
  only when they had something in them, so on a good week the walk read 1, 2, 4 and you could
  not tell a step you had finished from one the app had decided not to show you. An empty step
  now says "Inbox is empty" or "Nothing is overdue".
- **Goals are step 3**, between the overdue tasks and the projects. The numbering matches the
  order you work in.
- **"Projects with no goal" moved to the foot of the review.** It sat above step 1, putting a
  question that is not part of the weekly walk in front of the walk itself. It has no number,
  because it is a loose end to tidy when you have time.
- **A goal row can be acted on.** Right-click it for **Mark reviewed**, **Put on hold**,
  **Mark done / missed / dropped** and **Archive** — the menu the project rows have had since
  build 165. The review could say "nothing moved in 30 days" about a goal and offer no way at
  all to answer it.
- **A goal row carries its own icon**: the star for an aspiration, the target for a goal with a
  date.
- **"Achieved" is now "Done"**, the word settled in build 165. The review was the last place
  still using the old one.

The manual has a much fuller **Weekly review** section: what the top of the screen means, the
five steps in order, what the right-click menu does, and what every flag means.

## Build 170 · 14 September 2026

**The Map now speaks the same words as the rest of the app.** It is the oldest screen here and
it had not kept up.

- **A goal box carries the right icon.** A star when it is an aspiration, the target when it is
  a goal with a date — the pair the Goals screen and the sidebar have used since build 168.
  Both are gold, so the colour could never tell them apart.
- **The legend names them**, along the bottom of the Map, beside the colours for areas,
  projects, resources and the archive.
- **The second line under a box says what the note is.** A goal now begins with the word
  **Aspiration** or **Goal**; a goal with a date used to have no word at all.
- **A marked note says Done, Missed or Dropped** in those words. The Map was the one screen
  build 165 missed, so it alone still printed the raw word from the file — "Achieved" where
  everything else says "Done".

The manual has a much fuller **Map** section: what every icon means, what a solid and a dashed
line mean, and how the Map and the Goals screen relate.

## Build 169 · 14 September 2026

Two small things on the Goals screen.

**A goal no longer repeats the aspiration you are already looking at.** Inside an aspiration's
chain, every goal under it carried a **Serves…** chip naming that same aspiration. The chip
stays where it tells you something: when you open a goal on its own, and in **Goals with no
aspiration**. It is also gold now rather than pink — pink is the colour this app uses for an
area, and what the chip names is an aspiration.

**A project's open count sits next to the project.** "2 open" was pushed out to the right edge
of the column, away from the name it counts. With several projects under one goal the numbers
lined up as a column of their own and read as a separate list. They now follow the project's
name.

## Build 168 · 14 September 2026

**The sidebar Goals row now has the goal's icon, not the aspiration's star.** You spotted it:
"If you say that a goal is two circles, and an aspiration is a star. How come the goal button
to the left doesn't have the two circles?" You were right, and it was my mistake.

Until build 164 there was one goal icon, the star, and the sidebar row wore it. Build 164 split
the two apart on the Goals screen — star for an aspiration, target for a goal with a date — but
only there. So the row said **Goals** and showed the aspiration's star.

Now the star means one thing in the whole app: an aspiration. Everywhere else that shows the
goal a note serves picks the right one of the two:

- the sidebar row **Goals** carries the target
- a note's own header shows a star when the note is an aspiration, a target when it has a date
- the **Serves…** chip in a note header shows the star or the target, depending on which one
  it names
- the same for the goal shown on a note row in a list, and for the line under an action in the
  planner that says what it is in aid of

Nothing moved and nothing was renamed. Only the pictures changed.

## Build 167 · 14 September 2026

Two things you reported on 166.

**The All of them button has stopped wandering.** It was in the window's toolbar, so it sat
after whatever else each screen owned and landed somewhere different every time — and it had
no word next to it. It is now in a header row at the top of the Goals column, always in the
same place, with its name beside it: **ALL OF THEM**, or **ASPIRATION** / **GOAL** / **NOTE**
when you are looking at one.

**A goal with no aspiration now says what to do about it.** That group used to state the
problem and leave you to find the fix three screens away. Each of those goals now carries an
orange **Give it an aspiration** button that opens the list of your aspirations, and the group
heading is marked in orange with one line saying why it matters.

Orange rather than red on purpose: orange is what this app has always used for "look at this"
— past a target date, no next action, needs attention. A goal with no aspiration is a loose
end, not an error.

**The two icons, since you asked:** an **aspiration** is a **star** — the north star on
PARAGON's own icon, what you steer by and never tick off. A **goal with a target date** is a
**target** — what you aim at and hit on a day. The aspiration is the higher of the two: Area
→ Aspiration → Goal with a date → Project → Task.

## Build 166 · 14 September 2026

**Your whole life on one screen.** Your idea, and you chose the shape.

The **Goals** screen has a new button at the top right: **All of them**. Turn it on and every
aspiration is open at once, in one outline — each aspiration, the dated goals that serve it,
the projects under those, and the next action on each. Turn it off and you are back to one at
a time.

- It is a **list, not a drawing**. You asked for that, and you were right: the **Map** is
  already the drawn version, and a list can carry the target dates, the per cents and the next
  actions that a drawing cannot.
- Goals with no aspiration are at the foot, so nothing is left out of a screen that claims to
  be everything.
- On the iPhone the same button opens every aspiration in the list. Tapping one closes the
  rest and leaves you on that one.
- It is the same drawing of a chain as the one-at-a-time view, so the two can never disagree.

## Build 165 · 14 September 2026

**A goal or a project can now end three ways: Done, Missed or Dropped.**

Until now there was only **done**. So a goal you gave up on and a goal you reached were written
the same way, and your history said you reached everything you ever stopped working on.

- **Done** — finished, and it did what it was for.
- **Missed** — it is over and it did not happen.
- **Dropped** — you decided not to do it. Nothing failed; you called it off.

**Where you set it.** A new button in the note's header says how the note stands — press it and
pick. That is the first time a **goal** could be marked anything at all from inside the app; the
weekly **Review** could only ever do it for projects, and only "Mark done". The Review now offers
all three.

**What it changes elsewhere:**

- **A goal's per cent counts only Done.** A missed or dropped project is left out of the sum
  entirely. Counting it as finished would be untrue, and counting it as zero would hold the goal
  down for ever.
- **Anything that has ended leaves the working lists** — the Review, the next actions, the Map,
  the "move a task to" list. A goal you dropped is not work.
- On the **Goals** screen, goals that are over sit in closed groups at the foot, **one group per
  ending**, each named after it. A group called Done never holds a goal you missed.
- **Search** has boxes for **Missed** and **Dropped**.

**Nothing in your notes was rewritten.** Old words keep their meaning: `achieved` and `completed`
still read as Done, and `paused` and `someday` still read as On hold.

## Build 164 · 14 September 2026

**The Goals screen has icons now**, one for every link in the chain, and they are the ones the
rest of the app already uses.

- **Aspiration — a star.** The north star on PARAGON's own icon: the thing you steer by and
  never tick off.
- **Goal with a target date — a target.** The one new symbol. An aspiration and a dated goal
  were both gold stars before, which said they were the same thing. They are not.
- **Project — a flag**, as in the sidebar.
- **Task — a ring**, the same circle as a checkbox and the **Done** list.
- **Area — the four squares**, as in the sidebar.

They appear on the rows, on the goal's own screen and all the way down the chain, so the same
thing looks the same wherever you meet it.

## Build 163 · 14 September 2026

**The five small extras on the Goals screen**, the ones you asked for.

- **The measure is on the row.** Your `measure:` line — "cooking in it every day" — is under
  the goal's name in the list, not only inside the goal.
- **Days left beside the target date.** "2026-12-01 · in about 3 months", and **in orange**
  when the date has passed: "11 days over".
- **Goals that need attention are marked.** The same checks the weekly **Review** makes —
  nothing serving it, past its target, nothing moving for 30 days — so the two screens agree.
- **Reached goals fold away.** A goal you mark as reached leaves the lists above and gathers in
  a **Reached** group at the foot, closed. Press it to look back. The same happens inside an
  aspiration: its reached goals sit under a small **Reached** heading below the live ones.
- **What changed lately.** One line on a goal or aspiration: tasks finished in the last 30
  days, how many projects are finished, and when something last moved. If nothing can be
  counted, no line is shown at all — a line saying "0 tasks, no activity" would tell you less
  than nothing.

## Build 162 · 13 September 2026

**The Goals screen is the chain, top to bottom.** You chose this shape from a preview of three.

The **Goals** row in the sidebar no longer gives you a plain list of goal notes. It lists your
**aspirations** — the few things you are becoming. Choose one and everything working towards it
appears beside it:

- the **goals with a target date** that serve it, soonest first, each with how far it has come;
- the **projects** under each goal, finished ones struck through;
- the **next action** on each project, or **No next action** in orange when there is none.

Two groups make sure nothing hides. **Nothing serves these yet** holds aspirations with no goal
under them. **Goals with no aspiration** holds dated goals that stand on their own. Neither is a
fault; they just have to be visible.

Every dated goal says what it **Serves**, so you can see what it is in aid of without opening it.

**The note itself is one button away.** The **Note** button at the top of the column shows the
goal's own text; press it again for the chain. On the iPhone there is no second column, so an
aspiration folds open where it stands.

Searching still works: type in the search field and the ordinary note list comes back.

## Build 161 · 13 September 2026

**The search field holds words only — now it really does.** You sent a screenshot of the iPhone
where the field said *Search for a word* and contained `is:open`. That token came from the
**Not done** box, not from you. Build 157 promised the field was for words and the boxes were
for everything else, and it did not keep that promise.

- The field now shows and edits **only your words**. Ticking a box changes the boxes, never the
  field.
- Typing the syntax by hand still works. Write `type:project` in the field and the **Projects**
  box ticks itself; the token moves out of the field when you leave it.
- A phrase in quotes stays one phrase.

**The tick boxes start folded on the iPhone.** The boxes plus the keyboard left about two rows
of results. They are one press away, the arrow beside the field opens them, and while they are
folded the line underneath still says what you are searching for. On the Mac they are open as
before.

## Build 160 · 13 September 2026

**On the iPhone, Search now lets you put the keyboard away.** You reported that the result list
was very small, because the keyboard sat under the field and the tick boxes and nothing closed
it. Three ways now, so one of them is always to hand:

- **Search** on the keyboard itself closes it.
- **Swipe down over the results** and the keyboard goes away.
- A **Done** button sits above the keys.

Two more things on the phone:

- The tick boxes take less height there, so more of the screen is results.
- The keyboard no longer opens by itself when you arrive with a search already in the field —
  for example after tapping a tag. You came to read the results, not to type.

Nothing changed on the Mac.

## Build 159 · 13 September 2026

**Three more buttons now look like the rest of the app.** Since build 142 a two-state button in
PARAGON says which state you are in: the tint filled in with a solid border when it is on, grey
with a dashed border when it is off. Three buttons had not caught up.

- **Hide finished**, in a note's task box, is now that button. It used to swap its own symbol
  between an open and a closed eye, which could be read either way. It is always the closed eye,
  lit when finished tasks are hidden. The number of finished tasks sits beside it as plain text,
  so you can see it whether they are hidden or not.
- **The Calendar's Schedule / Note switch** was a segmented control. It is now a heading that
  says what you are looking at — SCHEDULE or NOTE — and one button beside it.
- **Arrange**, on the Map, was a plain button that looked much the same on or off. It is now lit
  when Arrange is on.

Nothing about what these buttons do has changed.

## Build 158 · 13 September 2026

**Quick capture on the iPhone is rebuilt.** You chose the shape and all four extras.

- **The words get the room.** The writing area fills the sheet instead of two cramped lines with
  an empty space under them.
- **It shows what it understood.** Write `>2026-09-15 !! #travel` and chips appear under the
  field: **Due 15 September**, **Priority !!**, **#travel**. If a chip does not appear, the app
  did not read that part — you can see it before you save.
- **Buttons write the syntax for you**: Today, Tomorrow, Date…, **!**, **!!**, **#tag**. You
  never have to remember it. Typing it by hand still works.
- **Where it goes** is a row of chips, not a dropdown. **A task** or **A note** are two words,
  not a switch labelled "As note, not task" — which was a double negative.
- **Save is a wide button above the keyboard.** It used to hang off the right edge, because the
  panel asked for a fixed Mac width of 460 points on a phone about 390 wide.
- The long syntax line moved behind the **ⓘ**, where it can be read whole.
- **The four small things:** the button says **Caught it** for a moment after saving; the tray
  symbol gives a short flourish; the empty field greets you differently each time; and a quiet
  line says how many you have caught today.
- The flourish is off when Reduce Motion is on in iOS Settings.
- The Mac panel keeps its shape, and gains the read-back chips and the syntax buttons.

## Build 157 · 13 September 2026

**Search is rebuilt around tick boxes.**

- The field at the top is now only for **words**. Everything else is a row of boxes you can see
  without opening a menu, so one look tells you what you are searching for.
- **Tasks**: Not done, Done, Overdue, Today, This week, This month, No date. Tick any of them
  and the results are tasks rather than notes — which the screen now says, where before it just
  quietly changed.
- **Kind of note**, **How the note stands** and **Tags** have their own rows of boxes.
- **Two boxes in the same row mean either of them.** That is new: before, picking a second one
  replaced the first. Boxes in different rows are added together.
- **Why “done” found nothing you wanted.** The word **done** and the **Done** box are two
  different questions, and the old screen made them look the same. Writing done searches for
  those letters in your notes; the Done box asks for finished tasks. The boxes make it plain.
- **When nothing matches, the screen says why.** That is the fault you found. Searching for the
  word **done** came back empty because a box was still ticked from before: `is:done done` asks
  for *finished tasks whose own name contains the word done*, which nobody has. The old screen
  showed that as a blank list. Now it says so, and tells you how many notes the word alone is
  in, and which boxes to untick.
- The button beside the field folds the boxes away on a narrow column, and a line then says the
  search in words.
- Everything you could type before still works, typed or ticked.

## Build 156 · 13 September 2026

- **The New note button is the one you chose**: a plus in a filled circle, in the colour of the
  section you are in — green in Projects, pink in Areas, gold in Goals. It was a grey pencil
  before, the same weight as everything else in the bar.
- The colour is the same one laid over the note column, so the button says which list it will
  add to. It still makes a note in the section you are looking at, and ⌘N still works.

## Build 155 · 13 September 2026

- **The Map's name is on the left now, like every other screen.** Its zoom and **Arrange**
  buttons had been put in the slot that sits *before* the window's name, so the word **Map** was
  pushed out past them. They have moved to the right, beside **Export**.
- **The window says "Time Blocks" when you are in Time Blocks.** It said "Actions". The heading
  inside the middle column still says **ACTIONS**, because that is what that column is.

## Build 154 · 13 September 2026

The note's toolbar, from your screenshot.

- **Rename has no button of its own any more.** It was a second pencil next to the Edit pencil,
  and a whole toolbar slot for something you do rarely. **The note's name now sits in the row
  under the toolbar, beside "Project" or "Area", and you press it to rename.** That is where its
  goal, its tags and its deadline already are, and all of those are changed by pressing them.
  On the iPhone rename stays in the **…** menu.
- **The Archive button shows the movement**: a small arrow coming down into the box, so it reads
  as "move this note to the Archive" rather than "here is the archive".
- **The Edit pencil is easier to see.** Both of its states are stronger now — still the tint
  with a solid frame when Edit is on, still grey with a dashed frame when it is off, only with
  enough contrast to read in a toolbar. The same lift reaches the **calendar** button in
  Calendar › Day, which uses the same control.
- With rename gone there is one pencil in that row, not two.

## Build 153 · 13 September 2026

- **Fixed, from your field test: each `TB:` is on its own row.** Two blocks written under each
  other were one paragraph in markdown, so they were drawn joined on one line. There is now a
  blank line between them in the daily note, which is what markdown needs, and it is right in
  any editor, not only here.
- **A plan line in Read mode is drawn as a block**, in the same orange as the planner, instead
  of as ordinary grey text.
- **The sidebar order changed, as you asked.** **All actions**, **Recent** and **Done** now sit
  together, straight above **Deleted**. The rest keeps its order.
- **All actions has a ring for an icon**, since **Done** is that same ring with a tick in it —
  and a task's own checkbox is the same circle.
- **A task now shows what kind of note it lives in.** In the planner's action list and
  everywhere else, the grey page beside a note's name became the note's own symbol: a star for
  a goal, a flag for a project, the four squares for an area, a calendar for a daily note, in
  that kind's colour. Two notes of different kinds no longer look identical.

## Build 152 · 13 September 2026

Your three points from the screenshot.

- **A plan line is written as `TB: 12:45-13:45 special time block`**, not as a bullet. It no
  longer renders as a list, and `TB:` says what the line is. Lines written before this still
  read exactly as they did; the next time a day's plan is saved, they are tidied to the new
  shape.
- **Time blocks are orange**, not teal. The lane, the cards, the buttons that make a block and
  the sheet all take the new colour.
- **Drag a block to move it** (on the Mac). Pick it up and slide it; it snaps to five minutes
  and shows its new time while you move. **Drag the grip at the foot of a block** to make it
  longer or shorter. A click without moving still opens the block for editing.
  On the iPhone a block is tapped, not dragged: the lane lives inside the page's scroll, and a
  drag there belongs to the scroll.
- **The block sheet is rebuilt.** The two long dropdowns are gone. There is a proper time field
  with **−** and **+** for quarter hours, a row of lengths to press (15 min up to 4 h), and one
  line underneath saying what it comes to: **09:30 – 11:00 · 1 h 30 min**.
- If you drag a block that is also in Apple Calendar, the event moves with it.

## Build 151 · 13 September 2026

- **A plan block can now be put into Apple Calendar, one block at a time.** Right-click a block
  in the planner (long-press on the iPhone) and tick **In Apple Calendar**. The same tick is in
  the block's own sheet, as **Also put this block in Apple Calendar**.
- A block that is also an event shows a small **calendar** symbol beside its time, so you can
  see which ones are out there without opening a menu.
- The event goes to the calendar you chose under **Settings › Apple Calendar › Time blocks
  go to**, the same one the old Time Blocks use.
- **It keeps up with you.** Change a block's name, its time or its length and the event moves
  with it. Take the tick off, or remove the block, and the event is deleted.
- **Nothing changed by default.** A block is still only a line in your daily note under
  **Plan**. This is the one way out, and only when you ask for it.
- One thing to know: if you edit a block's line **by hand** in the daily note, the app loses
  sight of which event belonged to it. The event stays in Apple Calendar — nothing you wrote is
  deleted behind your back — and you can remove it from the **Blocks in Apple Calendar** list.

## Build 150 · 13 September 2026

- **The planner is in the ordinary window now.** Choose **Time Blocks** and you get the day's actions in the middle column and the day itself — Calendar beside your own blocks, on one hour ruler — on the right. No floating window needed.
- **The floating window is still there** as an extra: **Go › Plan the Day…** (⇧⌘P). It shows the same three parts and can stay up while you work in a note.
- **Two events at the same time no longer sit on top of each other.** They stand side by side at half the width, three at a third, and so on. The same goes for your own blocks.
- **The blocks in Apple Calendar are one button away**: the small calendar symbol at the top right of the day. They are unchanged.
- **Confirmed, because you asked:** a block you make in the planner is never written to Apple Calendar. It is a line in the daily note under **Plan**, and nothing outside PARAGON ever sees it.
- Fixed: on the Mac the right-hand side said **No note open** when you chose Time Blocks. My mistake in build 148 — the change landed in the wrong half of the file.

## Build 149 · 13 September 2026

- **The Actions column in the planner is now made of real task rows.** Each one has a **checkbox**: tick it here and the task is ticked in its own note. Right-click a row (long-press on the iPhone) for the usual task menu — rename, give it a date, make it the next action, move it.
- **Every action shows what it serves:** the goal its note belongs to, in gold, or the area it sits in, in pink. A list of things to do says little without that.
- A line under the heading says what the list is: **due today or earlier, then your next actions**.
- **The column scrolls on its own**, so a long list no longer pushes anything about.
- The **+** button on a row is what makes a block for it. Pressing the words now edits the task instead.
- **On the iPhone the planner is one page**: the day's hours first, the actions under them. Three columns never fitted on a phone.

## Build 148 · 13 September 2026

- **Time Blocks in the sidebar now opens the planner.** In build 147 it still showed the old Apple Calendar form, and the planner was hidden behind a menu item. That was not what we agreed — my mistake.
- On the Mac the planner fills the right-hand side the moment you choose **Time Blocks**. The middle column keeps the Apple Calendar blocks, now under their own name, and has a button to open the planner in a window of its own.
- On the iPhone, **Time Blocks** is the planner. The **calendar** button at the top right leads to the Apple Calendar blocks.
- Nothing was deleted. The blocks you already made are still events in Apple Calendar and still work exactly as before.

## Build 147 · 13 September 2026

- **Plan the day.** A new screen with three parts side by side: the day's **Calendar** on the left, your own **Time blocks** in the middle, and the day's **Actions** on the right. Calendar and blocks hang on the same hours, so you see at once whether a block lands inside something already booked.
- **A block is only for you.** It says where you mean to be or what you mean to work on. It is never written to Apple Calendar and never becomes a task.
- **Blocks are kept in the daily note**, under a heading called **Plan**, as plain lines like `- 09:30-11:00 Deep work`. They sync with everything else, and you can read or correct them by hand in any editor.
- Press an action on the right to make a block for it. Press a block to change it, or right-click it (long-press on the iPhone) to remove it.
- **How to get there:** on the Mac, **Go › Plan the Day…** (⇧⌘P) opens it in its own window; on the iPhone, **Time Blocks › Plan the day…**.
- **The old Time Blocks are untouched.** Those are still real events in Apple Calendar, and the section still works exactly as before. The two kinds sit next to each other so the difference is visible.

## Build 146 · 13 September 2026

- **The month grid in Calendar › Day is off until you ask for it.** Thirty-one dated cells took more of the column than the day itself. A **calendar** button in the day's top row turns it on and off, lit when it is on, and it stays as you leave it.
- **A tag can no longer come out with a `#` inside it.** Typing "Claude #Productivity" in a tag field made the single tag `Claude-#Productivity`, which nothing could ever match on a task line. Every `#` is now taken out, not just one at the front, and repeated hyphens are squeezed.
- If you already have a tag like that: open **Tags**, right-click it (long-press on the iPhone) › **Rename…** and write it properly. It is fixed in every note and task at once.

## Build 145 · 12 September 2026

- **A tag can be renamed everywhere at once.** Right-click a tag in **Tags** (long-press on the iPhone) › **Rename…**. Every note and every task that carries it is changed — both the `tags:` lines and the `#tag` words.
- **A tag can be deleted everywhere.** Same menu › **Delete…**. The tag is taken out; the notes and the tasks themselves are kept.
- **A tag can be made before anything uses it.** The **Tags** screen has a field at the top: write a word, press **Make**. It is offered in every note's **Tags…** panel from then on, and the list shows it as **not used yet**.
- `#next` cannot be renamed or deleted: it is how the app marks a next action.
- A longer tag that starts the same way is never caught — renaming `#travel` leaves `#travelling` alone. Nor is a `## Heading`.
- If a note cannot be written, the app names the notes that still carry the old tag instead of letting it pass quietly.

## Build 144 · 12 September 2026

- **A note's tags can be set from the note.** The top row of every note now has a **Tags…** button. It opens a small panel: a field for a new tag, and under it every tag you already use, with a circle you press to put one on this note or take it off.
- Build 143 gave tags a screen and left them unwritable: the only way to tag a note was to type the `tags:` line yourself. That still works, and so does `#tag` on a task — all three ways write the same thing.
- A space in a new tag becomes a hyphen, and a leading `#` is added for you. A tag with a space in it could never be written as `#tag` on a task line.
- **Docs › How PARAGON works** now sets out all three ways in one place, under **Tools: templates, snippets and tags**.

## Build 143 · 12 September 2026

- **A new group in the sidebar, "Tools".** It holds **Templates**, **Snippets** and **Tags** — the three things you use *on* your notes rather than notes themselves. Press the word **Tools** to fold it away; it stays as you leave it.
- **Snippets has a row of its own.** It used to be one line inside Templates, where it was easy to miss. The list shows every block and what is in it, and the file is edited beside it (on the iPhone, one tap down).
- **Tags is new.** Every tag in your notes, most used first, with how many notes and how many tasks carry it. Press a tag to open it: the notes carrying it, then the tasks, open ones first. Press a note or tick a task straight from there — the list stays where it is.
- The field at the top finds a tag by name. Right-click a tag (long-press on the iPhone) for **Search for #tag**, which hands it to the Search screen.
- **Templates left the Actions list** and is now the first row under Tools.

## Build 142 · 12 September 2026

- **The add-a-task field says just "Add a task…".** The old grey text was eighty-four characters long. On the iPhone you only ever saw the first few words, and it vanished as soon as you started typing.
- **A new ⓘ button beside the field** opens what you can write there: a date, a date and a time, a priority, a tag, a repeat. It stays available instead of being almost readable once.
- **On the iPhone, Add and Snippet are now symbols.** The field gets about twice the width. **Add** only takes its colour when there is something to add.
- **The Edit / Read button is one pencil, not two symbols.** It used to show an eye while you were writing and a pencil while you were reading — the thing you would get, not the thing you were in. Now it is always a pencil: lit with a solid frame means you are writing, grey with a dashed frame means you are reading.
- The Mac's toolbar has the same pencil in place of the old Edit / Split / Preview switch.
- **Split view is gone**, on both the Mac and the iPhone. There are two modes now: writing and reading.

## Build 141 · 12 September 2026

- **A goal now shows how far it has come.** A bar and a per cent, worked out from the projects under it. It appears on the goal's own page, in the Goals list, and on the goal's row in **Weekly review**.
- **How the figure is worked out.** Every project under the goal counts the same, whatever its size. A project that is marked done counts as a whole one; a project still running counts as the share of its tasks that are ticked. The goal's figure is the average.
- **Areas are left out on purpose.** An area is something you keep up, not something that finishes, so counting one would hold its goal below full for ever.
- **An aspiration counts through its goals.** Each dated goal under it contributes its own figure, one share each.
- **A goal with nothing under it shows no bar at all.** That is not nought per cent; there is simply nothing to measure yet.
- **A goal whose projects are all finished is no longer called unserved.** Before this, marking the last project done made the goal read "No project or area serves this".
- A goal's page now also lists the finished projects under it, struck through and marked "done".

## Build 140 · 12 September 2026

- **"Hobby or homeless?" is now called "Projects with no goal".** The old heading was a piece of wordplay that meant nothing unless you already knew what it was getting at. The sentence under it now also says what to do.
- **A project can be given a goal from the note itself.** Press **Serves…** at the top of a project, the same button an area already had, or right-click the project in the list. Until now the review asked which goal a project served and the only way to answer was dragging its box onto a goal on the Map.
- A project is offered the dated goals first, an area the aspirations first.

## Build 139 · 12 September 2026

- **The sentence under "Hobby or homeless?" is readable again.** It was cut off after a few words; it now wraps onto as many lines as it needs.

## Build 138 · 11 September 2026

- **The rows in Weekly review no longer squash their own text.** In a narrow middle column the counts were being crushed until the words broke apart — "projects" became "project s" and a date came out over three lines. Each count now stays whole and moves down to the next line when it does not fit.
- Long project and goal names stop after two lines instead of running down the column.

## Build 137 · 11 September 2026

- **One date chooser, used everywhere a date is picked.** The same panel now opens for a project's deadline and for a task's date: a field at the top where you write 2031-12-01, a calendar underneath for dates close at hand, and **Clear**, **Cancel** and **Set**.
- Picking in the calendar fills the field in, and **Set** always reads the field. While the text is not a date the app can read, the hint under it turns red and **Set** is greyed out.

## Build 136 · 11 September 2026

- **A project's deadline can be typed.** The **Due** button now opens with a field at the top: write 2031-12-01 and press Return. The calendar is still there underneath for dates close at hand, and picking in it fills the field in.
- This was needed because a goal can be years away. Reaching December 2031 by pressing the calendar's arrow was about forty presses.

## Build 135 · 11 September 2026

- **Pressing a project under "Hobby or homeless?" no longer throws the review away.** The note opens beside the list on the Mac, or one screen forward on the phone, and the Weekly review is still there when you come back. Before this it jumped to the Projects section and there was no way back to where you were.

## Build 134 · 11 September 2026

- **An area can now say which aspiration it serves.** A **Serves…** button at the top of an area note, beside "Part of…", and the same choice when you right-click an area in the list. Aspirations are offered first.
- The app has always read that line — one of the review's flags says "No project **or area** serves this" — but the only thing that could ever write one was dragging an area's box onto a goal on the Map, which nobody would find. Now it is one click.
- This is what gives an aspiration a home: Endurance holds "an endurance athlete still racing at seventy" instead of it floating on its own.

## Build 133 · 11 September 2026

- **A goal with no date is now called an Aspiration**, not a "Life goal". PARAGON is PARA plus the aspiration, the goal and the north star, so the app may as well use its own word. The Horizon choice says **Aspiration**, and a dated goal's box says **Serves aspiration**.
- Only the wording changed. Nothing was written to your notes, nothing moved, and every existing goal is exactly where it was.

## Build 132 · 11 September 2026

- **The weekly review now checks the chain**, the first step of the aspiration work. Three new questions, all answered from notes you already have:
  - **A project that is due after the goal it serves.** That cannot be true and the goal still be reached, so it is flagged as needing attention.
  - **A dated goal that only an area serves.** An area is a standard you keep up, not a path to an outcome on a date — so the goal has no way of being reached yet. A goal reached through dated sub-goals is fine, and so is a life goal held by an area: that is exactly where a life goal belongs.
  - **Projects with no goal at all**, gathered into their own short list headed "Hobby or homeless?". These are never counted as needing attention and never shown as a problem: work with nothing above it is often exactly right. The review asks once, rather than colouring every such project red.
- **A project can now be given a deadline.** Press **Due** at the top of a project note and pick a date; press it again to change or clear it. Until now the app read a project's deadline but had no way to set one, so the "past its due date" check had never once been able to fire.
- Nothing in your vault is changed or required. Every check reads what is already there.

## Build 131 · 11 September 2026

- **Housekeeping only — nothing in the app changed.** The folders, targets and the Swift package inside the project were still called AMSPara; they are now called Paragon, so the project reads the same way the app does.
- You will not see any difference. If anything at all looks different from build 130, it is a mistake and worth telling me about.

## Build 130 · 11 September 2026

- **The app is called PARAGON.** The name under the icon, the window title, the Mac menu bar, the Help window, the share sheet on the iPhone, the permission prompts, the exported map's file name and this manual.
- Nothing underneath moved. It is the same app in TestFlight, updated the same way, and your vault, your reminders and your settings do not notice the new name.
- **On the Mac the application file is now PARAGON rather than AMSPara**, so Finder and the Dock say the right thing. After this update you may find the old AMSPara still sitting in your Applications folder: it can be dragged to the Trash. Keep the one that shows build 130.
- Four things keep the old name on purpose, because something else depends on each: the app's identity to Apple, the `ams-para:` marker that ties every mirrored reminder to its task, the hidden `.ams-para` folder in your vault, and the `amspara://` link other apps use to add to your Inbox.

## Build 129 · 11 September 2026

- **A new app icon**, the first step of the rename to PARAGON. A white frame now sits outside the gold goals frame, with a small star resting on its top edge. Everything inside — the four PARA squares and the tick — is unchanged.
- The star fades out at the two smallest Mac sizes, which only ever appear in a Finder list. It is there in the Dock, in the sidebar and on the Home screen.

## Build 128 · 11 September 2026

- **A single tap puts the cursor in a note on the iPhone.** No more pressing and holding. The cause was a link-tap handler added in build 114: a text view uses your tap to place the cursor, and having a second handler watching for taps made that ambiguous. It is gone.
- **Following a `[[link]]` on the phone is done in Read**, which is one tap away in the bar below the note. Edit is for writing, Read is for reading and following links.
- The Read / Edit button is now just its icon, in a border.

## Build 127 · 11 September 2026

- **A Read / Edit button on the iPhone**, in the bar at the bottom of the note where it is always in reach. It says what it will switch to. A note left in Read looks exactly like an editor that refuses to type — which is what went wrong yesterday — so it is one tap now instead of a setting buried in the ⋯ menu. Split is gone from the phone; it was never useful on a screen that size.
- **The note text is no longer penned into a small window while you edit.** It grows to its full height and the page scrolls as one thing, so a long note reads properly instead of showing a slice of itself.

## Builds 123 to 126 · 11 September 2026

- Four builds spent chasing a fault that was not there. Typing in a note on the iPhone appeared to be broken; it was in fact set to Read, where there is nothing to type into. The changes made and undone in between left the app exactly where it started. Build 127 fixes the real inconvenience — and makes Read impossible to be stuck in without noticing.

## Build 122 · 11 September 2026

- **Fix: on the iPhone the long press into the Work section only ever worked once.** It opened Work the first time and did nothing every time after, until the app was quit. Now every press opens it. (The Work row at the foot of the Browse list was still there in the meantime — that was the way back in.)

## Build 121 · 10 September 2026

- **The "More" fold in the new-note sheet is gone.** Everything is on screen at once: name, kind, and whatever settings apply to that kind. Nothing to open.

## Build 120 · 10 September 2026

- **Fix: ⌘N opened an empty second window instead of the new-note sheet.** macOS puts its own **New Window** on ⌘N and it was winning; the app's New Note had the same shortcut and never got a look in. ⌘N is now New Note, and New Window is gone from the File menu — one window is what this app is for.

## Build 119 · 10 September 2026

- **New note (⌘N) asks one thing, not nine.** The name field is first with the cursor already in it, so a note is a name and Return. Under it, the four kinds as coloured buttons — the same gold, green, pink and blue as the sidebar — and one line saying what that kind is for.
- **Everything else is behind "More".** Template, what an area is part of, a goal's horizon and target date, the goal a project serves. It is shut every time the sheet opens, and the label says what is inside so you know when to open it.
- **A project can now name the goal it serves as you make it**, instead of being opened afterwards to add the line by hand.
- The heading says **New project**, not "Projects" — it is one note, not the list it lands in.

## Build 118 · 10 September 2026

- **Back and Forward.** Follow a link to another note and **Back** brings you where you were — the ‹ button at the top left of the window, ⌃⌘←, or **Go › Back** in the menu bar; ⌃⌘→ goes forward again. It remembers the whole trail, not just the last step, and steps over notes deleted in the meantime. (The iPhone already had its own back arrow.)
- **A link to a note that does not exist yet can make it.** ⌘-click the link — or click it in the new **Not made yet** list in the note's **Linked notes** section — and you are asked what kind of note it should be. It is created with the link's own words as its title, opened, and the link works from that moment. A link written inside a work note makes a work note.
- Links with no note behind them are no longer silent: they are listed under **Not made yet**, so a link you meant to follow up is visible rather than forgotten.
- **`[[Note|call it something else]]` and `[[Note#a heading]]` now work everywhere.** They already worked in Preview; clicking them in the editor, and the Linked notes lists, went looking for a note with the whole phrase as its name and never found one.
- While notes are still arriving from iCloud, the app no longer says a note does not exist — it says how many are still coming. Saying otherwise is how you end up with two copies of the same note.

## Build 117 · 10 September 2026

- **Fix: the long press could not open Work on the iPhone.** The "Browse" title the press belongs to was drawn behind iPhone's own large title, so nothing ever reached it. The title is now the small one at the top of the screen and takes the press properly — and opening Work goes straight to it instead of only adding the row at the foot of the list.
- **A second way in on the iPhone: long-press the "Build 117" line** at the very bottom of the Browse list. Easier to hit than the title.

## Build 116 · 10 September 2026

- **Fix: choosing a note from the `[[` list spun the app.** Writing the chosen title told the editor to update, which told the app to update, which told the editor again. The chosen title is now written once and everything the editor reports back waits until the screen has finished drawing.

## Build 115 · 10 September 2026

- **Fix: the `[[` list was cut off at the bottom of the editor.** When the cursor is near the foot of the note there is no room under it, so the list now opens upwards instead — and it always stays inside the editor rather than sliding off an edge.

## Build 114 · 10 September 2026

Linking notes with `[[ ]]`.

- **Type `[[` and a list of your notes drops under the cursor.** Keep typing to narrow it, ↑ ↓ to move, Return or a click to put it in. It completes to `[[Title]]` and leaves the cursor after the brackets.
- **⌘-click a link to open that note** (a tap on the iPhone, and a plain click in Preview). An ordinary click still just places the cursor, so editing is never hijacked; on the Mac the pointer turns into a hand over a link.
- **Linked notes is now two lists: "Links to" and "Linked from"**, so you can see who points at whom instead of one mixed pile. Links in the text count as well as `goal:`, `area:`, `parent:` and `related:` lines.
- **Work notes and ordinary notes never see each other.** Inside a work note, `[[` offers work notes; everywhere else it offers the rest of the vault.
- A link to a note that does not exist yet says so when you click it. Making one from the link comes next.

## Build 113 · 10 September 2026

- **The coloured line along the top of the right-hand panel is gone.** Only the even tint is left.

## Build 112 · 10 September 2026

- **A separate place for work notes.** Plain notes in a `Work` folder in your vault, kept out of Today, All actions, the Map, the weekly review, the main search — and out of Reminders. No projects, no goals, no dates: notes and a list of them, with its own search box.
- **It is not in the sidebar.** To open it: **long-press the PARA heading** in the sidebar on the Mac (or ⌃⌘W), and **long-press the Browse title** on the iPhone. The row appears until you press **Hide** or quit the app.
- The Work folder is only created when you make the first note there, so a vault without work notes shows no sign of it.

## Build 111 · 10 September 2026

- **The iPhone gets the section's colour too.** The phone has no right-hand panel, so the note screen itself carries the tint of the section you came in through.

## Build 110 · 10 September 2026

- **The gradient at the top of the right-hand panel is gone.** The section's colour now sits evenly over the whole column, with the hairline along the top.

## Build 109 · 9 September 2026

- **The section's colour on the right-hand panel is stronger**, both over the whole column and in the wash at the top — the setting you chose from the preview.

## Build 108 · 9 September 2026

- **The section's colour now sits over the whole right-hand panel**, not only the top of it: the faintest tint everywhere, a little more at the top, and the hairline. The note's own text area keeps its plain background so reading and writing are unaffected.
- The "Linked notes" heading takes the note's colour, like "Tasks" already did.

## Build 107 · 9 September 2026

- **The right-hand panel now carries the colour of the section you are in** — green in Projects, pink in Areas, gold in Goals, blue in Resources and Templates, and so on. A hairline along the top and a wash that has faded away before it reaches the text. It follows the section rather than the note, so it stays put as you click from one note to the next.

## Build 106 · 9 September 2026

- **A sync will not start while notes are still coming from iCloud.** It would only see part of your vault. The app says how many are outstanding and asks you to try again in a moment. (Even before this, a sync never deleted a reminder whose note it could not read — that rule is what kept your Reminders intact today.)
- **The app is now told when a note arrives** instead of looking every ten seconds. macOS reports what iCloud is doing with the vault's files, so notes appear as they come down. The old check stays underneath as a backstop.

## Build 105 · 9 September 2026

- **A note iCloud cannot deliver now says "still coming from iCloud"** rather than showing a technical file error. Build 104's fix stands; this is the wording and the count behind it.

## Build 104 · 9 September 2026

**This is the fix for the empty vault.** Your diagnostics showed the app had loaded exactly one note and had not failed to read a single file — it never saw them. When iCloud has not sent a note to a device it can leave a hidden marker where the file belongs, and the app's note listing skipped hidden files. Finder showed you `Testproj.md` with a cloud; the app looked in the same folder and found nothing at all.

- **The app now sees those markers, counts them, and fetches the notes behind them** — a few per load, so it never sits still, with the rest listed as "still coming from iCloud".
- **Opening such a note now fetches it** instead of reporting it missing.
- Neither the restore nor anything you did caused this. The notes were in iCloud the whole time.

## Build 103 · 9 September 2026

- **Copy Diagnostics has a shortcut that works.** It was ⌥⌘D, which is macOS's own "hide the Dock" — the app never saw it. It is **⌃⌘D** now (control, not option), and it is still in the Help menu.

## Build 102 · 9 September 2026

- **A vault that is all in iCloud now fills in gradually instead of stopping the app.** Waiting for a note to come down takes time, so the app waits for a handful per load and asks for the rest, then picks up the next few seconds later. You see the count going down rather than a frozen app — and the phone cannot be killed for taking too long.

## Build 101 · 9 September 2026

- **The app now reads a note the way TextEdit does.** This is the real cause of today's scare. When iCloud keeps a file's contents off the Mac, a plain read of it fails — so TextEdit could open a note while the app called it unreadable and drew an empty vault. The app now asks macOS for the file properly, which makes iCloud fetch it first and wait for it. Notes appear whether or not they happen to be downloaded.
- **Fix: the iPhone app could be killed at launch.** Since build 95 the app asked iCloud about every file in the vault before it finished starting up. On a phone that can take long enough for iOS to give up and close the app. That now happens in the background, out of the way of starting.

## Build 100 · 9 September 2026

- **The app no longer shows an empty vault when it simply cannot read your notes.** If iCloud has the contents and this device does not, the app used to draw "No projects yet" — which looks exactly like losing everything. It now says how many notes are still coming, at the foot of the sidebar and in place of the empty-section message, with an **Ask iCloud again** button.
- **It asks iCloud for those notes itself.** A note it could not read because the contents are not here is now requested there and then, so it arrives without you going into Finder.
- **A sync report lists them too**, so it is plain that a sync ran while part of the vault was missing — and, as before, nothing is deleted in Reminders for a note the app cannot see.

## Build 99 · 9 September 2026

Hardening, first part: the things the app does that touch several notes at once.

- **Moving an action between notes can no longer lose it.** It used to be taken out of the first note and then written to the second; if that second write failed — the note had just changed on the other device — the action was gone from both. The order is turned round: the receiving note is written first, so the worst case is the action appearing twice, and the app says so and tells you which one to delete.
- **Making a note out of an Inbox line can no longer lose the line.** The line was removed first and the note made afterwards, so a name already in use meant the line vanished and no note appeared. The note is made first now.
- **Renaming tells you when it could not follow every link.** A rename rewrites `goal:`, `area:`, `parent:` and `[[links]]` in every note that named the old title. Failures were silently ignored, leaving links pointing at a title that no longer existed. Now you are told how many notes still name the old title, so you can search for it.
- **A rename makes a backup first.** It is the one action that can touch every note in the vault.
- **Rearranging a list reports once, not once per note.** And a note whose file changed while you were dragging is written again rather than skipped.
- Underneath all of these: when a note has changed on disk in the moment between reading and writing, the app now re-reads it and makes the same change to what is actually there, instead of giving up. Nothing of the other device's work is overwritten.

Hardening, second part: the backups.

- **Restoring a backup no longer stops halfway.** A single file it could not write used to abort the whole restore, leaving the vault half old and half new with no word about which. It now restores everything it can and tells you exactly which files it could not put back.
- **A backup is no longer lost to one unreadable file.** The same problem the other way round: one file that could not be copied meant no backup at all that day. Those files are skipped, listed inside the backup in `skipped.txt`, and the rest is saved. If nothing at all could be copied, you are told rather than left with an empty folder that looks like a safe copy.
- **A second backup in the same minute was invisible.** It got a slightly different folder name that the app could not read back, so it never appeared in the list and was never cleaned up.
- **A backup asks iCloud for anything missing first**, so it does not quietly copy a vault with holes in it.
- Restoring is now covered by tests: that a deleted note comes back, that a note made after the backup is left alone, that your current text is kept as a backup of its own first, and that a file it cannot write is reported.

## Build 96 · 9 September 2026

- **The manual explains iCloud.** "Mac and iPhone together" now says how the files actually move between the two devices, why a new note or template can take a moment to appear on the phone, what the "coming from iCloud" line means, and what to do if something looks stuck.

## Build 95 · 9 September 2026

- **A new template made on the Mac now arrives on the iPhone.** iCloud does not send a file to the phone until something asks for it; until then there is only a hidden stub, which the app walked straight past — so the template looked as though it had never left the Mac. The app now asks iCloud for everything it is missing at launch, when you open a vault and once a minute after that. Templates still on their way are listed as "coming from iCloud".
- **The same was true of notes**, not only templates: one written on the Mac could stay invisible on the phone. Fixed by the same change.
- **A note or template that is on its way is no longer written over.** Because the stub is not the file, the app thought the note was missing and could make a fresh empty one in its place — which would then collide with the real one in iCloud. Everything that creates, renames or archives a file now counts a file that iCloud is still sending as being there.

## Build 93 · 9 September 2026

- **Fix: the Templates list drew its rows on top of each other.** The headings and the rows below them overlapped. Plain sections now, with a fold arrow in each heading.
- **Fix: New template really asks what it makes.** The choice was in a Mac alert, which quietly drops anything that is not a text field — so the picker never appeared and every new template came out a project. It is a proper panel now, with the name, what it makes, and a sentence explaining what a template is for.
- **The Save button says "Saved" when there is nothing to save**, instead of going grey. Your typing is written a moment after you stop; the dimmed button made it look as though nothing had happened.
- **A template edited on one device now reaches the other.** The app watches the notes for outside changes but was not watching the Templates folder, so an edit made on the Mac sat there until the phone was restarted.
- A template that is not the default for its kind says so: "One way to start a project note. Pick it under New note › Start from."

## Build 92 · 9 September 2026

- **Fix: you can type in a template.** The editor showed the file but would not take a keystroke on the Mac. It is the same editor the notes use now — proven, and it colours the markdown while you write.
- **Templates save themselves** a moment after you stop typing, and when you switch to another one or leave the section. **Save** (⌘S) is still there when you want to be sure.

## Build 91 · 9 September 2026

- **The manual now says "long-press" where it meant it.** It said "right-click" throughout, which is a Mac instruction and no help on the iPhone. Every place that offers a menu now names both, and there is a line near the top saying that right-click on the Mac is long-press on the phone.

## Build 90 · 9 September 2026

- **Templates are grouped and colour-coded** by the kind of note they make — Goals gold, Projects green, Areas pink, Resources blue — and each group folds.
- **You can have more than one template for the same kind.** Press **+** to add, say, a "Client project" beside the plain Project one; it starts as a copy of the current one. When a kind has more than one, **New note** grows a **Start from** picker. The template named after its kind stays the default.
- **Rename** and **Delete** a template by right-clicking it. Deleting removes only the template; notes made from it are untouched.
- **Fix: templates can be opened and edited on the iPhone.** Tapping one did nothing there — the phone had no way to push the editor. It opens like a note now.

## Build 89 · 9 September 2026

- **Fix: the note screen's top bar on the iPhone.** Edit / Split / Preview, Archive, Rename and Delete were all separate buttons up there, and on a phone they collided — the three-way switch was squeezed into a few overlapping letters next to the title.
- They are one **⋯** menu now: the view mode at the top, then Rename, Archive and Delete. The Mac keeps the row of buttons, which it has room for.

## Build 88 · 9 September 2026

- **Templates, in the app at last.** A new **Templates** section in the sidebar lists the files a new note starts from — Project, Area, Resource, Goal, Daily, Weekly — and lets you edit and save them without leaving AMS PARA. They were always there in your vault's `Templates` folder; now you can reach them.
- **Snippets.** Ready-made blocks of tasks you drop into a note: press **Snippet** beside Add a task. The app starts with **Delegate**, **Waiting for**, **Meeting**, **Decision**, **Errand** and **Follow up**.
- A snippet can ask for words. `{{who}}`, `{{what}}` and the like are filled in from a small form; `{{date}}`, `{{tomorrow}}` and `{{week}}` are worked out for you.
- Snippets live in `Templates/Snippets.md`, one `##` heading each — add, rename or delete them by editing that file, in the app or anywhere else.
- Help › How it works now lists every template and snippet and what is in them.

## Build 87 · 9 September 2026

- **You can no longer be in Arrange mode without noticing.** A tinted strip runs across the top of the map while it is on, saying what a drag will do and how many boxes are marked, with **Reset all** and **Done** in it. Esc leaves the mode too.
- **The zoom and Arrange buttons moved to the left** of the Map's toolbar, where the eye starts. Export stays on the right.

## Build 86 · 9 September 2026

- **Fix: tapping a box and sweeping a rectangle work again.** In build 85 neither did, and it was my mistake twice over.
  - Every box was placed in a way that made its touch area cover the whole map, so the box drawn last quietly swallowed every click anywhere on the canvas. Boxes now claim only their own space.
  - The tap and the drag were two separate gestures on the same box, and they argued over which one a click belonged to. One gesture now handles both: no movement means a tap, movement means a move.
- The background works the same way — sweep to mark, click to clear — through a single gesture.

## Build 85 · 9 September 2026

- **Mark boxes by sweeping a rectangle.** On the Mac, with **Arrange** on, drag across the empty background and every box the rectangle touches is marked.
- It **adds to** what you already tapped rather than replacing it, so tapping single boxes and sweeping a cluster can be used together.
- On the phone a drag across the background scrolls the map, so there is no rectangle there; tapping boxes works as before.

## Build 84 · 9 September 2026

- **Move several boxes at once on the Map.** With **Arrange** on, tap boxes to mark them — the toolbar counts them — then drag any one of them and the whole set moves together, keeping its shape.
- Tap a marked box again to unmark it, tap the empty background to clear the marks. Turning Arrange off clears them too.
- Dragging a box that is not marked still moves only that box, and leaves your marks alone.
- Right-click a marked box › **Place these N automatically** hands the whole set back to the layout.

## Build 83 · 9 September 2026

- **Park the map's boxes where you want them.** A new **Arrange** button in the Map's toolbar. While it is on, dragging a box moves it and it stays where you let go; while it is off, dragging links things as before. One drag never means two things.
- **The position lives in the note**, as a `map: 320,180` line in its frontmatter — so it travels with the note when you rename or move it, it is the same on the Mac and the iPhone, it is in your backups, and zooming does not disturb it. Delete the line in any editor and the app places the box again.
- Notes you have not placed are still arranged by the app, around the ones you have. A brand new note can therefore land on top of a box you parked; move either one.
- **Right-click a box while arranging › Place this one automatically**, or **Reset all** in the toolbar, hands them back to the layout.
- Only proper notes can be parked; task chips and the dashed group boxes always follow the layout.

## Build 82 · 9 September 2026

- **The Map is now something you work in, not only look at.** Drag a box onto another and the link is written into the notes:
  - a **project onto an area** puts the project in that area;
  - a **project or area onto a goal** makes it serve that goal;
  - an **area onto another area** makes it a sub-area;
  - a **goal onto a goal** makes it a subgoal;
  - a **task chip onto a project or area** moves the task there.
- The box under the pointer is outlined while it would take the drop. A pair that means nothing is refused and the drag springs back.
- The map redraws straight away, so you see the new shape immediately.
- Boxes still can't be dragged to a position of your own choosing: the layout is worked out from your links, so a hand-placed box would be moved again by the next change.

## Build 81 · 9 September 2026

- **Export the Map.** A new **Export** button in the Map's toolbar: **PDF** (vector, so it prints and zooms without going fuzzy), **PNG**, **Copy image**, and **Copy as outline** — the same tree as indented text you can paste anywhere. The Mac asks where to save; the phone opens the share sheet.
- **Help is now something you can navigate.** How it works and Version history are no longer one long scroll: every heading opens and closes, and a search box at the top filters the page down to the parts that mention what you typed, already opened. **Open all** / **Close all** in the same row.
- **The manual has been reorganised** to match: related things sit together (renaming and deleting are under Notes, the sync preview under Reminders sync, Recent and Search under "Finding things again"), the Inbox has a section of its own, and long sections have sub-headings.

## Build 80 · 9 September 2026

- **Deleted.** A new sidebar section holding the notes you have deleted, newest first. Each one has **Put back**, which returns it to the folder it came from, and **Delete for good**; **Empty** in the toolbar clears the lot.
- **This closes a real hole on the iPhone.** Deleting used to put the file in the Mac's Trash, which the phone has no equivalent of — there the note was simply removed, and iCloud then took it off the Mac too. Now both behave the same way.
- Deleted notes are kept for **30 days** and then cleared out on their own. They sit in a hidden folder inside the vault, so they cost you nothing and never sync to Reminders.
- The wording follows: the button is now **Delete**, and it says where the note is going.
- Only whole notes are kept. A task deleted from a list is still gone straight away.

## Build 79 · 9 September 2026

- **The Inbox "File it" column now shows the shape of your vault.** Two headings — **Projects** in green, **Areas** in pink — instead of one long run of cards.
- **Sub-areas sit under their area**, indented, on a faint tint of their own colour and joined to the parent by a thin line, so a family reads as a family. They say "Sub-area" rather than "Area".
- Any area with sub-areas has a small **chevron** to fold its family away when the list gets long.
- Every card is still a click target and a drop target, exactly as before.

## Build 78 · 9 September 2026

- **Recent.** A new sidebar section listing the notes you opened most recently, newest first, of any kind. It survives quitting the app, and **Clear** in the toolbar empties it. On the phone it is under Browse › Plan.
- **Calendar › Notes.** A fourth view next to Day, Week and Month: every daily and weekly note you have written, newest first, with the first line of what you wrote so a day is recognisable. It has its own search field.
- **All actions** is now on the phone too, under Browse › Plan.

## Build 77 · 9 September 2026

- **Rename a note.** Right-click it in the list on the Mac, or long-press it on the phone → **Rename…**. Works for projects, areas, sub-areas, resources, goals and archived notes. The note screen also has a **Rename** button in its toolbar.
- The file on disk is renamed with it, and **every link follows**: `goal:`, `area:`, `parent:`, `related:` and any `[[wikilink]]` in another note is pointed at the new name, so nothing comes loose.
- The note's own `# Heading` is updated too, when it still said the old name. Headings further down are left alone.
- A name already taken by another note is refused rather than overwriting it.
- The list in Apple Reminders follows on the next sync — the tasks keep their reminders.

## Build 76 · 9 September 2026

- **Rename a task anywhere.** Right-click a task on the Mac, or long-press it on the phone, and the menu now has **Rename…**. The line turns into a field; type and press Return. Works in a note's task list, in Today, in All actions, in Done and in the calendar day.
- The date, repeat rule, tags, subtasks and the task's identity in Apple Reminders all stay as they were — only the wording changes.
- Renaming a **next action** no longer loses the marker: the badge is put back after the rename.

## Build 75 · 9 September 2026

- **Fix, properly this time: picking an inbox line works again.** Build 71 made the rows draggable and double-clickable, and on the Mac either of those takes the click the list needs to select a row — so no line could be marked, and nothing could be filed. Both are gone. Click a line, then click where it should go, exactly as before build 71.
- Renaming a line is on its **⋯ menu** (and the right-click menu): **Rename…**. Double-click is not back yet; I would rather leave it out than break selecting again.
- Dragging a line from the Inbox onto a destination is gone with it. Clicking a destination does the same thing in one click.

## Build 74 · 8 September 2026

- **Fix: you can pick an inbox line again.** Build 71's double-click-to-rename was swallowing the click the list needs to select a row, so marking a line and then pressing a destination stopped working. Sorry — selecting, the single keys and "click a destination" all work as before, and double-click still renames.
- **Sub-areas are now where you can find them.** Open an area note and the top row has a **Part of…** button: click it and pick the area it belongs to, or "Not part of another area" to take it back out. The right-click menu on an area in the list has the same choices.
- **New note › Area** now has a **Part of** picker, so a sub-area can be made as one from the start.
- Any area can now be picked as the parent, not only the top-level ones. Choosing one that is itself a sub-area lifts it up first — asking for "Yoga under Mobility" means Mobility is the level above.

## Build 73 · 8 September 2026

- **Sub-areas.** An area can now sit under another area: Mobility under Health, or Yoga, Pliability and Stretching under Mobility. Right-click an area › **Part of** and pick where it belongs, or pick "Nothing" to take it back out.
- The Areas list shows them indented under their area, and the small chevron folds them away.
- A sub-area is a normal note in every other way: its own tasks, its own list in Apple Reminders, its own box on the Map (drawn under its area), and its own destination in the Inbox "File it" column and in a task's **Move to** menu, where it reads "Health › Mobility".
- Arranging by hand still works and stays inside the family: a sub-area moves among its siblings, an area among the other areas.
- The note itself shows **Part of Health** at the top; click it to go there.
- Areas nest one level only. An area that already has sub-areas cannot become one until its children are moved out.

## Build 72 · 8 September 2026

- **Move an action to an area, not just a project.** Right-click any task › **Move to** now lists your active projects *and* your active areas (and the Inbox, if it is not already there). Before this, the menu only offered projects, so a task that had landed in the wrong area could not be moved back from the menu.

## Build 71 · 8 September 2026

- **Edit an inbox line where it sits.** Double-click it, or right-click › Rename. Enter saves. The date, tags and any subtasks stay as they were.
- **Drag an inbox line straight onto a destination** in the right-hand column, as well as clicking one.
- The stray arrow next to the "…" button on each inbox line is gone.
- **New note** now sits above the list it adds to, instead of over on the right by the search field.

## Build 70 · 8 September 2026

- **All actions.** A new sidebar section with every open task in the vault, grouped by the note it belongs to, with a filter for All, With a date, No date and Next actions. Tick tasks off in place, or press Open to go to the note. No more remembering a search.
- **Arrange projects and areas by hand.** Drag a note up or down in the list and it stays there. The position is written into the note itself as `order: 20`, so the Mac and the iPhone agree, and so does the "File it" column in the Inbox. Notes you have never dragged stay in alphabetical order, after the arranged ones.

## Build 69 · 8 September 2026

- **Fix: coming back to the Inbox shows "File it" again.** If you had opened a note elsewhere — including one you had just made from an inbox line — the right-hand column kept showing that note instead of your destinations. The Inbox now always opens on sorting; the raw note appears only when you ask for it with "Open the Inbox note".

## Builds 67 and 68 · 8 September 2026

- **The Inbox's right-hand column is now "File it".** It used to repeat the same list of tasks the middle column already shows. It holds the line you are sorting — with room to read a long one in full — and under it your active projects and areas, each with its open count.
- **Drag a line onto a destination, or select it and click one.** Either way it moves, and the selection steps to the next line so you can keep going.
- **New note from this line…** turns a captured line into a project, area or resource of its own when no destination fits.
- Goals are deliberately not destinations: they are direction, not lists to file work into. The raw Inbox note is still one click away.

## Build 66 · 8 September 2026

- **The Inbox is now a sorting screen.** There is only ever one inbox note, so the middle column used to be a list of one. It now holds everything waiting to be sorted, a line at a time, with a capture box at the top for typing new items straight in.
- Each line has **Today**, **Tomorrow** and **Pick a date** to hand, and a menu for the rest: move it into a project or area, turn it into a project, area, resource or goal of its own, block time for it, or delete it.
- **Keyboard**: ↑ and ↓ to move down the list, **T** for today, **M** for tomorrow, **D** for done, **⌫** to delete. The selection moves on by itself, so a full inbox takes a minute.
- When you reach the end it says **Inbox zero** instead of showing an empty list. The note itself stays readable in the right-hand column.

## Builds 63 to 65 · 7-8 September 2026

- **A gold frame around the app icon.** The four PARA squares now sit inside a gold ring, in the same colour goals have everywhere else in the app: everything you keep serves the goals around it.

## Build 62 · 7 September 2026

- A build server fix: it no longer asks Apple for a new signing certificate on every run, which had filled up the account's allowance. Nothing in the app changed.

## Build 61 · 7 September 2026

- **The Calendar section now uses the whole window.** The right-hand column shows the selected day as a schedule: hours down the side, your Apple Calendar events in place and in their own colours, and your time blocks drawn on top of them. A red line marks now.
- **Time blocks live there.** Press "Block time", or double-click an hour, to reserve one. Click a block to change its title, time, length, calendar or notes, or to delete it. All of it writes to Apple Calendar as before, so it shows on every device.
- **Drag a task onto an hour** and that hour is blocked for it, with a link back to the note it came from.
- All-day events and tasks due today without a time sit in a strip above the clock, so nothing is hidden.
- A **Schedule / Note** switch at the top of the column: the daily note is one click away, and it opens by itself when you pick a note.

## Builds 58 to 60 · 7 September 2026

The Calendar section's day view, rebuilt.

- **A month grid of our own** instead of the small system date picker: it fills the column, the cells are big enough to read and to drop a task onto.
- **Dots under the days** so you can see the shape of a month at a glance: green for tasks due (red if something is overdue), blue for calendar events, grey for a day that already has a note.
- **Week numbers** down the left.
- **The day itself below the grid** — its calendar events, what is due, anything undated in the daily note, what got done, and a button to open or create the note. It used to be a list of every daily note in the vault, newest first.
- **A proper header**: the day written out, its week number, and what it holds.
- **Moving around**: arrows for the previous and next day, a Today button, separate arrows for the month, and the left and right arrow keys once the calendar has focus.

## Build 57 · 7 September 2026

- Notes only. Both apps now come from TestFlight and Xcode is out of the loop; this build records that.

## Build 56 · 7 September 2026

- **The Mac app comes from TestFlight too.** One press of the build button now sends both the iPhone app and the Mac app. The Mac app installs into your Applications folder like any other app, appears in Spotlight and the Dock, and tells you itself when a new version is ready. No more quitting, pulling and pressing play in Xcode.

## Build 55 · 7 September 2026

- **The Xcode project carries your signing team.** Until now Xcode had to be told by hand which Apple account signs the app, which meant the project file was changed on your Mac every time you pressed play, and those changes then got in the way of the next Pull. The team is part of the project now, so pressing play no longer modifies anything.

## Build 54 · 7 September 2026

- **Hide finished tasks.** The task list under a note header can leave out what is done or cancelled. The switch is on the header row of the Tasks box ("Hide finished"), and in Settings › Tasks. A finished task that still has open subtasks is always shown, so nothing open can disappear. The file is untouched: the tasks are still there in the text and in Reminders.

## Build 53 · 7 September 2026

- **The note screen scrolls on the iPhone.** A note with a long task list ran off both ends of the screen at once: the first tasks were hidden behind the title bar, the last behind the tabs at the bottom, and nothing would move. The whole screen is one scrolling page now, so every task is reachable.
- **"Add a task" stays put.** It sits just above the tabs instead of being the last thing on the page, so you no longer have to scroll to the bottom to add something.
- The Mac and iPad keep the layout they had.

## Build 52 · 7 September 2026

- **One build number everywhere.** TestFlight used to count its own uploads, so the phone said "Build 50" while TestFlight said "1.0.5". Now TestFlight uses the app's own number, the one at the bottom of the sidebar and on the Browse tab. Both say the same thing.

## Build 51 · 7 September 2026

- **A sync button on the iPhone.** Today and Inbox have one in the top right corner, and Settings › Reminders sync has "Sync now". Until now the phone could only wait for the automatic sync, which also meant iOS never got round to asking for permission to use Reminders.

## Build 50 · 7 September 2026

- The app now declares which screen rotations it supports, which Apple requires before an upload is accepted. On the iPhone and iPad it can be used in any orientation.
- The TestFlight build job uses the newest build machine and the newest Xcode, because Apple only accepts builds made with the current system.

## Build 49 · 7 September 2026

- Fixes in the TestFlight build job: it now signs with the Apple team from the new `ASC_TEAM_ID` setting, and makes its log folder before writing to it. Nothing in the app itself changed.

## Build 48 · 7 September 2026

- **The iPhone app can now come from TestFlight.** A new build server job builds the phone app and sends it to Apple, so new versions reach the phone by themselves: no cable, no Xcode, no seven-day expiry. The one-time setup is in TESTFLIGHT.md and happens entirely in a browser.

## Build 47 · 7 September 2026

- **The editor draws markdown while you type.** Headings grow and turn bold, task boxes are coloured, a finished task is struck through, dates and priorities and tags stand out, and the syntax characters fade into the background. The text in the file does not change at all: it is still the same markdown, only easier to read.
- Bold, italics, `code`, quotes, `[[links]]` and the settings block at the top of a note are all shown for what they are.

## Build 46 · 7 September 2026

A pass over how the app looks.

- **The editor reads like a document,** not like code: proportional type, more line spacing, wider margins.
- **Empty sections say what belongs there** and offer the button that fills them, instead of a bare line of text. Projects, Areas, Resources, Goals, Archive, Done and the note pane each have their own.
- **Today starts with the date** and how much is due, and the sections read more calmly.
- Headings above the task list and the linked notes are quieter and carry their count.

## Build 44 · 7 September 2026

- **Backups.** The app saves a copy of the whole vault before every sync and once a day, keeping the last ten. They are plain folders in the vault under `.ams-para/Backups`, so you can also open one in Finder and drag a single note back. Settings › Backups has "Back up now", "Show in Finder" and "Restore a copy", and a switch for the backup before each sync. Restoring saves what you have now as a backup first, and leaves notes made since then alone.
- **See what a sync would do.** The sync button is now a menu: "Sync now", "Show me what would change…" and "Last sync report…". The preview rehearses the whole sync on a copy of your vault and a copy of your reminders, so the numbers are exactly what a real sync would do, and nothing is changed. From the preview you can go straight to "Sync now".
- **A readable sync report** instead of one line: what was created, updated, deleted, anything that changed in both places, and anything worth knowing.

## Build 43 · 7 September 2026

- **The `^t` markers are hidden in the editor.** Every synced task carries a marker like `^t3cd432` that links it to its reminder. It is still in the file, so NotePlan and the sync keep working, but the editor no longer shows it, so you cannot delete it by accident while editing.
- **A lost marker repairs itself.** If a task did lose its marker, the next sync recognises the task by its note and title and gives the same marker back, instead of deleting the reminder and making a new one. Anything you had added to that reminder stays.

## Build 42 · 7 September 2026

- **iPhone layout.** On a phone the app shows tabs: Today, Inbox, Browse and Capture. Browse holds Goals, Projects, Areas, Resources, Archive, Calendar, Time Blocks, Done, Review, Map, Search and Settings. Tap a note to open it, swipe back to return. iPad and Mac keep the three columns.

## Build 41 · 7 September 2026

- **Next action per project.** Right-click a task in a project: "Make this the next action". It gets a "next" badge, shows on the project row, and Today lists one next action per active project.
- **Drag tasks between notes.** Drag a task from any list onto a note in the middle column, or onto Inbox in the sidebar. Subtasks travel along, and the reminder follows on the next sync.
- **Reschedule with one click.** Right-click a task: Today, Tomorrow, Next Monday, In a week, Pick a date, Remove date.
- **Repeating tasks.** Right-click › Repeat: every day, week, 2 weeks, month, 3 months, year. When a repeating task is ticked, here or in Reminders, the next one appears below it with the next date. In the file it is `@repeat(weekly)`.
- **Done.** A new sidebar section with everything completed, day by day, for the last 30 days, and a count for this week.
- **Project progress.** Project rows show a small bar with done and total tasks, and "Due in 12 d" or "3 d overdue".
- **Drag tasks onto the calendar.** Drop a task on a day in the month grid or the week list to set its date.
- **Time block from a task.** Right-click a task › "Block time for this…" opens Time Blocks with the title filled in and a link back to the note.
- **Weekly plan.** The weekly note shows all seven days. Drop tasks onto a day to plan it there, tick them off in place.
- Under the hood: new files no longer need the project file rewritten, so pulls stop clashing with your Team setting after this one.

## Builds 39 and 40 · 6 September 2026

Hardening after a code audit. Nothing new to learn; the app is more careful with your files.

- A note changed on the iPhone, in iCloud or in another editor is never overwritten. The app reloads such changes every few seconds and when it comes to the front. If you were typing in that note at the same time, your version is kept as a "(conflict …)" copy next to it.
- Unsaved typing is written before every sync, before ticking a task, and when the app quits or goes to the background.
- Frontmatter lines the app does not understand (comments, nested values, keys with spaces) are kept exactly as written. Windows line endings are read correctly. Quoted values no longer gain backslashes.
- Reminders sync: renaming a project moves its reminders instead of cancelling its tasks; a second device never deletes reminders for notes it has not received yet; a task line copied into another note gets its own id; ids typed into a reminder title cannot hijack a task; a failure while talking to Reminders no longer leaves half-done work.
- A note the app cannot read is skipped and logged instead of hiding the whole vault. Files in Windows text encoding are read.
- Archiving a second note with the same name keeps both. Cancelled tasks keep their done stamp.
- Capture links can no longer point at files outside the vault or at the app's own settings; only web and mail links are kept. Captures that cannot be filed yet wait in the outbox instead of being dropped.
- Choosing a folder that cannot be opened leaves the current vault working.

## Build 38 · 6 September 2026

- Help window with "How it works" and this version history (Help menu on the Mac, Settings on the iPhone).

## Build 35 · 6 September 2026

- Settings › Apple Calendar lists every calendar with a switch, and a picker for the calendar new time blocks go to.
- New Time Blocks section: reserve blocks of time as events in Apple Calendar, separate from tasks. Click to edit, right-click to open in Calendar or delete.
- Every event in Today and daily notes can be opened in the Calendar app.

## Build 34 · 6 September 2026

- Root cause of the "columns hidden under the toolbar" problem fixed: the window no longer grows when a task is added, a section is opened or the list changes.

## Build 33 · 6 September 2026

- Today and daily notes show the day's Apple Calendar events above the tasks. Read only. Can be turned off in Settings.

## Build 32 · 6 September 2026

- Map: a top-down diagram of goals, areas, projects, tasks, resources and archive. Click a box to see its connections and open the note.

## Build 31 · 6 September 2026

- Move any note except the Inbox to the Trash: toolbar button, ⌘⌫, or right-click in the list. Goals can be archived.

## Build 30 · 6 September 2026

- Opening "Linked notes" no longer pushes the editor out of the window.

## Builds 28 and 29 · 6 September 2026

- Build number at the bottom of the sidebar.
- Help › Copy Diagnostics (⌥⌘D) copies a log for reporting problems.
- Following a goal link or a linked note navigates in two steps, the way two clicks would.
- Goal references match their goal even when case, punctuation or length differ. A missing goal shows a message in the bottom banner instead of a pop-up.

## Builds 22 to 27 · 6 September 2026

- The goal link in a project no longer creates a stray resource note.
- Several fixes for state changes during redraws: list selection, sheet and alert dismissal, search field text, saving when a note is swapped out.

## Build 21 · 6 September 2026

- Goals above PARA: life goals and dated goals, `goal:` links from projects and areas, the goal dashboard and goal flags in the weekly review. Goals never sync to Reminders.

## Build 20 · 5 September 2026

- Colour throughout the app: Projects green, Areas pink, Resources blue, Archive grey, Goals gold.

## Builds 16 to 19 · 5 September 2026

- App icon.
- Fix for the frozen window when opening a sheet.
- Fix for state changes published during view updates.

## Builds 10 to 15 · 5 September 2026

- The Xcode project, Info.plist, entitlements and shared scheme are committed, so the repository opens directly in Xcode. The project is regenerated only when its spec changes, keeping your signing Team.
- The Swift package moved into `Core/` so Xcode can open the project.

## Builds 7 to 9 · 5 September 2026

- Quick capture: menu bar panel, iOS share extension, `amspara://capture` link.
- Full-text search with filters for type, status, tag, area, folder, due date and open or done.

## Builds 4 to 6 · 5 September 2026

- Due times on tasks, subtasks, alarms in Reminders.
- Weekly notes, and week and month overviews in the Calendar section.

## Builds 1 to 3 · 5 September 2026

- Continuous integration on a Mac runner: core tests, macOS and iOS builds on every push.
- Daily notes with a calendar, markdown preview with clickable wikilinks, weekly review.

## Foundation · 5 September 2026

- The core: markdown notes with frontmatter, NotePlan style tasks, the PARA vault, the note index, and the two-way Reminders sync engine with tests.
- The app: sidebar, note list, editor with preview, task checklist, settings, example vault.
