# `⌃⌥→` resumes on the current step when parked

## Why

When the user copies something of their own, the queue parks with the cursor unchanged. The global hot key `⌃⌥→` then calls `advance()`, which moves the cursor *and* resumes, so the parked item — usually one the user loaded but had not pasted yet — is skipped. The primary button, which is labelled `Next item ⌃⌥→`, already does the opposite: while parked it reads `Resume` and puts the current item back. So the shortcut shown on the button does something different from the button.

This bites hardest in the app's main use case, live demos and screen recordings: load step 3, copy a URL from the browser, press `⌃⌥→`, and step 3 is silently skipped.

## What Changes

Behaviour the user sees:

- While parked, `⌃⌥→` resumes the queue on the **current** item and puts it back on the clipboard, without moving the cursor. While running it advances one item, as before.
- The `Queue` menu's `Next item` (`⌘]`) behaves the same way, so every control named "Next item" matches the primary button.
- `Skip` in the main window and `→` in the popover are unchanged: they always move to the next item, parked or not. They remain the way to skip ahead deliberately.
- Parked at the end of a list (end-of-list setting `Stop`), `⌃⌥→` resumes on the last item; pressing it again parks at the end, as advancing past the last item always does.

Implementation:

- `App.swift`: the `⌃⌥→` hot key and the `Queue › Next item` menu action call `AppStore.togglePaste()` (the primary button's action) instead of `advance()`.
- `ClipboardQueue/README.md` and the root `README.md`: describe the new behaviour.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `queue-advance`: "The user advances the queue explicitly" — the parked scenario now distinguishes resuming controls (primary button, `⌃⌥→`, `Queue › Next item`) from skipping controls (`Skip`, popover `→`).

## Impact

- Code: `App.swift` only. `AppStore` is unchanged; `togglePaste()` already implements resume-or-advance and is covered by tests.
- `lists.json` schema: unchanged.
- Permissions: no new prompt.
- Design fidelity: no visual change. The status-bar legend `⌃⌥→ skip · ⌃⌥← back` is unchanged; while running, the hot key still skips to the next item.

## Non-goals

- Changing `Skip`, the popover `→`, `⌃⌥←` or `Back`.
- Renaming the status-bar legend or any other copy.
- Renaming internal identifiers such as `togglePaste()` or `HotKey.skip`.
