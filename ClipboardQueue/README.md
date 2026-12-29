# Clipboard Queue (macOS)

Native SwiftUI implementation of the `clipboard-queue-app` Claude Design handoff
(`Clipboard Queue.dc.html`, frames 1a and 1b).

## Build & run

From the repo root:

```bash
./run dev             # debug build, then open the app
./run build           # release build of build/Clipboard Queue.app
```

No Xcode required — `./run build` calls `build.sh`, which builds with SwiftPM and assembles the `.app`
bundle around the executable, then ad-hoc signs it.

## Tests

```bash
./run test            # from the repo root: format, lint, then swift test
```

Swift Testing, run by SwiftPM (the Command Line Tools are enough). The tests
cover the models, the seed, and `AppStore`'s queue logic: advancing, end of
list, parking on an outside copy, capture on copy, empty lists, editing and
persistence, and sending feedback, with the network stubbed. Each test gets its own `AppStore` with a temporary save file, a
private pasteboard and a scratch defaults suite (`Tests/.../Harness.swift`),
so running them never touches your lists, clipboard or settings. Views, the
menu-bar popover and the global hot keys are not covered; check those by
running the app.

The `pre-push` hook (`.githooks/pre-push`) runs `./run verify` from the repo
root, which lints, builds the app bundle and runs the tests with the coverage
gate, before every push. CI runs the same check on each pull request.

## What's implemented

**Main window (design 1a)** — fixed 1000×640, light appearance.

- 236px sidebar: `LISTS` header, list rows (accent-filled when live, white dot,
  name + meta), `+ New list` and `⌥ Settings` footer actions. The design draws
  its own traffic lights in the 52px header, so the native window buttons are
  hidden and the drawn ones are wired to close/minimise/zoom.
- Pane header: list name, item count, `Edit items`, `Capture on copy`.
- "On the clipboard now" panel: pulsing accent dot (1 → .35 over 1.8s), current
  item in monospace, `Next up ·`, the `n of N` counter captioned `in queue`,
  progress bar, and the `Next item ⌃⌥→` / `Back` / `Skip` / `Reset` controls
  with the end-behaviour note.
- Item list: zero-padded numbers, per-state colours, accent-tinted current row
  with a 3px inset accent bar, `ON CLIPBOARD` / `DONE` tags. Clicking a row
  jumps the queue to it. Auto-scrolls to keep the current item visible.
- Status bar: live queue state (`Queue holds the clipboard`, `Parked — you copied something else`, `Finished — end of list`, or `Not saved — changes will be lost when you quit` after a failed save) · `⌃⌥→ skip · ⌃⌥← back`.

**Menu-bar popover (design 1b)** — 330px, opened from a status item that shows
`▤ 4/20` in the accent colour (grey when parked). List name, counter, progress,
clipboard card with current + next, primary/←/→ controls, and the
`Switch list… ▸` / `Open main window ⌃⌥C` / `Quit ⌘Q` rows. `Switch list…`
swaps the popover body for a list picker.

**Real behaviour**

- Every cursor move writes the current item to `NSPasteboard.general`.
- A pasteboard change the app didn't make = the user copied something of their
  own, so the queue **parks** (keeps its place, primary button becomes
  `Resume`) rather than fighting for the clipboard — the design's "copying
  something outside the app parks the queue" note.
- `Capture on copy` appends externally copied text to the active list.
- Global hot keys via the Carbon API (no Accessibility permission needed):
  `⌃⌥→` next item, `⌃⌥←` back, `⌃⌥C` open the main window. In-app menu
  equivalents: `⌘]`, `⌘[`, `⌘R`, `⌘0`. `⌃⌥→` and `⌘]` act like the primary
  button: while parked they resume on the current item instead of skipping
  it (`hotkey-resumes-current`). `Skip` and the popover `→` always move on.
- Lists persist to `~/.clipboardqueue/lists.json`. A first launch seeds one
  list, `Git demo` (8 commands, cursor at 01). An existing save file is never
  overwritten or migrated: one that can't be read is renamed to
  `lists.unreadable.json` (then `-2`, `-3`…) and an alert says so. To get fresh starter content, see
  "Start over" in the root README.
  Builds before the move stored lists at
  `~/Library/Application Support/ClipboardQueue/lists.json` and nothing reads
  that path any more. The schema is unchanged, so carrying old lists forward is
  a one-time copy — quit the app first, or the next save overwrites it:
  ```sh
  mkdir -p ~/.clipboardqueue
  cp "$HOME/Library/Application Support/ClipboardQueue/lists.json" ~/.clipboardqueue/lists.json
  ```
- The design's three props are real settings (⌘, or the sidebar's Settings):
  accent (the four specified swatches), end-of-list stop/loop, row density
  comfortable/compact.
- About shows the version and the git commit the app was built from.
- `Send Feedback…`, under About in the app menu, posts a message and an optional
  email to a Google Form with the app's name, version and build. It is the only
  thing the app sends over the network, and only when you press `Send`.

## Deliberate deviations

- **System-wide ⌘V interception is a non-goal, not pending work.** The design's
  premise — "every ⌘V pastes the current item and loads the next one" — would
  need a `CGEventTap` and Accessibility permission, and we decided against it
  (`openspec/changes/drop-paste-interception-ui`). The app instead owns the
  clipboard and you advance it yourself: paste, then `⌃⌥→`. All UI copy was
  re-worded to match, so no surface claims to watch for pastes — including the
  item list, where the design's `pasted` row tag reads `DONE`
  (`relabel-pasted-row-tag`). Reversing this
  decision needs its own proposal.
- **The seeded content deliberately no longer matches the mock.** The design
  shows five lists and a 20-item `Demo — Q3 signups` of invented signups —
  names, emails, a phone number, an address, signup codes — plus a list of
  payment card numbers. None of it is real, but all of it reads as real, and
  this app pastes the current item straight into whatever window you are in.
  A first launch now seeds one short Git demo list instead
  (`openspec/changes/.../seed-git-demo`). Layout is untouched;
  the sidebar simply has one row to draw.
- **Inconsolata** is used when installed, otherwise SF Mono (`Theme.mono`). The
  design loads it from Google Fonts; the app ships no font file.
- `Edit items` opens a one-item-per-line editor and `New list` creates a list —
  affordances the mock shows but doesn't specify behaviour for.

## Layout

```
Sources/ClipboardQueue/
  App.swift            @main + AppDelegate: window, status item, popover, hot keys, menus
  AppStore.swift       lists, cursor, pasteboard ownership, parking, persistence
  Models.swift         ClipList / QueueItem / Accent / Density + seed data
  Theme.swift          every colour and font from the design, one place
  Components.swift     button styles, pulse dot, progress bar, traffic lights
  MainWindowView.swift design 1a
  MenuBarView.swift    design 1b
  Sheets.swift         settings + item editor
  Feedback.swift       one feedback submission: fields, request, sending
  FeedbackView.swift   the Send Feedback window
  HotKeys.swift        Carbon hot-key registration
Tests/ClipboardQueueTests/
  Harness.swift        isolated AppStore: temp save file, private pasteboard, scratch defaults
  ModelsTests.swift    models and seed content
  AppStoreTests.swift  queue, parking, editing and persistence behaviour
  FeedbackTests.swift  feedback fields and send failures, with the network stubbed
```
