# Show the real build in About, and add Send Feedback…

## Why

About always reads `Version 1.0 (1)`, so nobody can tell which build they are running. There is also no way to report a problem from inside the app. The engineering rules (`app.md`) ask for both.

## What Changes

What the user sees:

- About Clipboard Queue shows the version, the git commit the app was built from, and a link to the public GitHub repo.
- A `Send Feedback…` item sits under About in the app menu. It opens a small window with a message, an optional email, and `Send`.
- If sending fails, the window says why and keeps the text. Closing the window keeps a draft too, until the app quits.

Implementation: `build.sh` writes the commit into the bundle's `Info.plist`. A new `Feedback` type builds and sends one submission to the Google Form that every app shares. See `design.md`.

## Capabilities

### New Capabilities

- `about-panel`: what the About panel says about the running build.
- `send-feedback`: writing and sending feedback from the app.

### Modified Capabilities

None.

## Impact

- Code: `App.swift`, new `Feedback.swift` and `FeedbackView.swift`, `build.sh`, and the tests.
- Network: this is the app's first network request. It happens only when the user presses `Send`, and carries the message, the email, and the app's name, version and build.
- `lists.json` schema: unchanged.
- Permissions: no new prompt.
- Design fidelity: the handoff has no feedback window or About panel. Both use standard macOS controls.

## Non-goals

- Releases. The repo has none, so the version stays `1.0` and the commit is what identifies a build.
- Feedback or About buttons in the popover.
- Attaching logs, lists or clipboard contents to feedback.
- Keeping a draft after the app quits.
- Checking that the email address is valid.
