# Design

## Context

`Persistence.loadLists()` returns `nil` both when there is no file and when the file can't be read or decoded. `AppStore.init` seeds and saves on `nil`, which is what overwrites the file. `saveLists` and the `url` property, which creates the folder, discard their errors.

## Files

- Changed: `AppStore.swift` (`Persistence` and `AppStore`), `App.swift` (the alert), `MenuBarView.swift` (the caption). `MainWindowView.swift` needs no change, because it already shows `statusNote`.
- Changed: `AppStoreTests.swift`, and `Harness.swift` for the new throwing save.
- Changed: `AGENTS.md`, `ClipboardQueue/README.md` and the root `README.md`.
- New: none. No dependency or build step.

## Decisions

### Reading throws; `nil` means only "no file"

`loadLists()` becomes `throws -> [ClipList]?`. Only a "no such file" error gives `nil`. Every other error is thrown. It no longer creates the folder; saving does that.

### Rename the file, then start fresh

The alternatives were:

- **Leave the file and refuse to start.** Safest for the file, but it blocks someone who opens the app just before a demo.
- **Leave the file and never save.** Nothing is lost on disk, but everything done in that session is. It is the fallback when renaming fails.
- **Ask the user.** They can't judge the file's state from an alert, and renaming is easy to undo.

### The name is `lists.unreadable.json`, not `lists.json.bak`

The README tells users to move their own lists to `lists.json.bak` before starting over, so that name could already hold a good copy. `FileManager.moveItem` fails when the target exists, so trying the next number can't overwrite anything.

### An alert for a failed load, text for a failed save

A failed load happens once, at launch, and the user has to act on it. Saves happen on every advance, so an alert there would interrupt a live demo.

`AppStore` holds what the alert says. `AppDelegate` shows it in `applicationDidFinishLaunching`, once the window exists. The store shows no interface itself, so tests can check the outcome.

### Reuse two existing strings

`queue-status-display` keeps the layout fixed. The window reuses the status bar text. The popover has no status text, so its card caption changes instead of a new row being added.

### Retrying

There is no timer. Every save writes all the lists, so the next change retries and catches up.

## Risks / Trade-offs

- [The status bar text is small and easy to miss] → the popover shows it too. A warning on quit is a possible follow-up.
- \[`Not saved` hides the queue state\] → the primary control still shows whether the queue is running or parked.
- [A file that is unreadable only for a moment is renamed] → its contents are intact, and the alert says where it is.

## Testing

Automated, each with `Harness`:

- Damaged file: invalid JSON in `lists.json`. Compare the kept file's bytes.
- Rename fails: an unreadable file in a folder set to read-only, restored in cleanup.
- Save fails, then works: a plain file where the folder is expected, then removed.

By hand, because views have no tests: the alert, the status bar and the popover caption.
