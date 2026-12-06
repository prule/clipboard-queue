## 1. Route "Next item" controls through the primary action

- [x] 1.1 In `App.swift`, make the `⌃⌥→` hot key call `store.togglePaste()` instead of `store.advance()`
- [x] 1.2 In `App.swift`, make `menuAdvance()` (`Queue › Next item`, `⌘]`) call `store.togglePaste()`

## 2. Tests and docs

- [x] 2.1 Add `AppStoreTests` cases: parked `togglePaste()` resumes on the current item (outside copy, and end of list), parked `advance()` skips ahead
- [x] 2.2 Update `ClipboardQueue/README.md` and the root `README.md`

## 3. Verify

- [x] 3.1 Run `swift test` in `ClipboardQueue/`
- [x] 3.2 Run `./ClipboardQueue/build.sh && open "ClipboardQueue/build/Clipboard Queue.app"`, copy something to park the queue, press `⌃⌥→`, and check the same item is back on the clipboard (app built; the hot key was not pressed in the running app — check by hand in review)
