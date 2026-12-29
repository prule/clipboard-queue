# Keep lists that can't be read, and say when lists aren't saved

## Why

If `lists.json` exists but can't be read, the app starts as if it were a first launch and saves the `Git demo` list over it. One typo in a hand-edited file loses every list, with no message, although `starter-content` already promises that an existing file is never overwritten. Failed saves are silent too: on a full disk, edits look saved and are gone at the next launch.

## What Changes

What the user sees:

- When `lists.json` can't be read at launch, the app renames it to `lists.unreadable.json` in the same folder, never overwriting an earlier one, and then starts with the starter list. An alert says what happened, why, and where the file is.
- If the file can't be renamed either, the app leaves it alone and saves nothing until it is relaunched. The alert says so.
- While the lists aren't being saved, the status bar reads `Not saved — changes will be lost when you quit`, and the popover's `Clipboard` caption reads `Clipboard · not saved`. Both go back to normal after the next save that works.

Nothing changes when the file loads and saves normally, or on a real first launch.

Implementation: reading and saving report their failures instead of hiding them, `AppStore` keeps the result, and the views show it. See `design.md`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `list-storage-location`: adds what happens to a file that can't be read, and that the user is told when lists aren't being saved.
- `starter-content`: "Existing user data is never replaced by seeding" now covers a file that can't be read.
- `queue-status-display`: the status bar and the popover caption report unsaved lists.

## Impact

- Code: `AppStore.swift`, `App.swift` (the alert), `MenuBarView.swift` (the caption), and the tests.
- `lists.json` schema: unchanged.
- Permissions: no new prompt.
- Design fidelity: two strings change, and only while lists aren't being saved. The alert is the standard macOS one, which the design doesn't cover.

## Non-goals

- Repairing a damaged file, or recovering some of its lists.
- Keeping backups or older versions of the lists.
- A warning when quitting with unsaved lists.
- Noticing edits made to `lists.json` while the app is running. The README already says to quit first.
- Reporting a hot key that could not be registered.
