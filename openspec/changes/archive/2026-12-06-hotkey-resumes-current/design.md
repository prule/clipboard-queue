# Design

## Files

- Changed: `ClipboardQueue/Sources/ClipboardQueue/App.swift` (`registerHotKeys()` and `menuAdvance()` call `store.togglePaste()`).
- Changed: `ClipboardQueue/README.md`, root `README.md` (behaviour description).
- Changed: `ClipboardQueue/Tests/ClipboardQueueTests/AppStoreTests.swift` (scenarios for resume vs. skip while parked, including at the end of a list).
- New: none. No dependency or build step added.

## Why route through `togglePaste()`

The primary button already surfaces `⌃⌥→` and already calls `togglePaste()`. Pointing the hot key at the same intent makes the shortcut and the button identical by construction, rather than duplicating resume logic in `App.swift`.

## Testing

`App.swift`'s wiring has no automated test (hot keys and menus are checked by running the app). `AppStore` tests pin the two intents the controls now map to: `togglePaste()` resumes on the current item while parked (after an outside copy and at the end of a list), and `advance()` still skips ahead while parked.
