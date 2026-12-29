# Tasks

## 1. Keep an unreadable file

- [x] 1.1 Add tests to `AppStoreTests` for a damaged file, an earlier kept file, a file that can't be renamed, a restored file, and a valid file with no lists. Verify: the first three fail and the last two pass
- [x] 1.2 Make `loadLists()` return `nil` only when there is no file and throw otherwise; in `AppStore.init`, rename the unreadable file before seeding, and stop saving if that fails. Verify: the tests from 1.1 pass

## 2. Report failed saves

- [x] 2.1 Add tests for a save that fails, one that then works, and `statusNote` while running, parked, at the end of a list and on an empty list. Verify: they fail
- [x] 2.2 Make `saveLists` throw, record the outcome in `AppStore`, and use it in `statusNote`. Verify: the tests from 2.1 pass

## 3. Show it

- [x] 3.1 In `App.swift`, show the alert at launch when the file couldn't be read, with the reason and the path. Verify: launch with a damaged `lists.json`
- [x] 3.2 In `MenuBarView.swift`, change the clipboard card's caption while lists aren't saved. Verify: open the popover with the folder set to read-only

## 4. Docs

- [x] 4.1 Say in the root `README.md` and `ClipboardQueue/README.md` what happens to an unreadable file and how to restore it, and remove the fixed gaps from `AGENTS.md`. Verify: follow the restore steps once

## 5. Check the whole change

- [x] 5.1 Back up `~/.clipboardqueue` first, because 5.2 works on the real folder. Verify: the copy has the same `lists.json`
- [x] 5.2 Run `./run verify`, then `./run dev`: check the alert, the status bar, the popover caption and a normal launch by hand, then restore the backup. Verify: `./run verify` passes and the original lists are back
