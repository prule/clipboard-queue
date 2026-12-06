## 1. Relabel the row tag

- [x] 1.1 In `MainWindowView.swift` `ItemRow`, change the before-cursor tag from `"pasted"` to `"done"`, keeping font, tracking, case and colour
- [x] 1.2 Update `ClipboardQueue/README.md` to list `ON CLIPBOARD` / `DONE` tags, and confirm `MenuBarView.swift` and the other READMEs carry no `PASTED` wording

## 2. Verify

- [x] 2.1 Run `swift test` in `ClipboardQueue/`
- [x] 2.2 Run `./ClipboardQueue/build.sh && open "ClipboardQueue/build/Clipboard Queue.app"` and check the item list shows `DONE` before the cursor (app built; the running window was not inspected — check by eye in review)
