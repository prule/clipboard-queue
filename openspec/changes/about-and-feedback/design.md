# Design

## Context

Beacon and ScriptRunner already do both. This follows them, except where noted.

## Decisions

- **The commit is `CFBundleVersion`.** `build.sh` sets it on the copied `Info.plist`, before signing, from `git describe --always --dirty`. The standard panel then shows `Version 1.0 (abc1234)` with no code. A build outside a git checkout, such as from a source ZIP, says `unknown`.
- **The repo link goes in the panel's credits**, as the rules ask.
- **`Feedback` holds the logic, the view stays thin.** It builds the request, sends it, and turns any answer but a 2xx into an error. Tests give it a `URLSession` with a stubbed `URLProtocol`, so they never touch the network.
- **An AppKit window owned by `AppDelegate`**, like the main window. It is kept after closing, which is what keeps the draft.
- **After a send, the form empties and says thanks**, in place of Beacon's separate confirmation screen. No state has to be reset when the window opens again.
- **The fields are disabled while sending**, so text typed during a send can't be cleared by its success.
- **Standard button styles**, not the drawn ones from `Components.swift`: those have no disabled look, and the rules ask for standard controls.

## Files

- New: `Feedback.swift`, `FeedbackView.swift`, `FeedbackTests.swift`.
- Changed: `App.swift`, `build.sh`, `ClipboardQueue/README.md`, `AGENTS.md`, `openspec/config.yaml`.
- No dependency. One new build step: setting the commit.

## Risks

- Google answers 200 even when a field id is wrong, so no test can prove that the fields arrive. One real submission, checked in the linked Sheet, does.
