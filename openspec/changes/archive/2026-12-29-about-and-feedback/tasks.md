# Tasks

## 1. Real build details in About

- [x] 1.1 In `build.sh`, set `CFBundleVersion` in the bundle to `git describe --always --dirty`, before signing. Verify: the built `Info.plist` holds the commit
- [x] 1.2 In `App.swift`, open the standard panel with the repo link in its credits. Verify: open About and click the link

## 2. Send feedback

- [x] 2.1 Add `FeedbackTests` for the encoded fields, a blank message, an accepted send, a refused send and no connection. Verify: they fail
- [x] 2.2 Add `Feedback.swift`. Verify: the tests from 2.1 pass
- [x] 2.3 Add `FeedbackView.swift`, its window and the menu item. Verify: open it, close it with a draft and reopen it

## 3. Docs

- [x] 3.1 Describe both in `ClipboardQueue/README.md`, add the new files to the source layouts, and update the gap in `AGENTS.md`. Verify: `./run lint`

## 4. Check the whole change

- [x] 4.1 Run `./run verify`, then `./run dev`: check About, a draft, a failed send with Wi-Fi off, and that the queue and its hot keys still work. Verify: `./run verify` passes
- [x] 4.2 Send one real submission and check every field in the linked Sheet. Verify: name, version, build, message and email are each in their own column
