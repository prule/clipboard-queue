# Relabel the item list's `PASTED` row tag

## Why

In the main window's item list, every row before the cursor is tagged `PASTED`. The app never detects pastes — the archived `drop-paste-interception-ui` change made that a deliberate non-goal — so a row is "before the cursor" because the user advanced past it, not because anything was pasted. The tag therefore implies paste detection and breaks the `queue-status-display` requirement "No surface promises paste interception". It survived that change's rewording because the scenarios named the status bar, controls and counter but not the row tags.

## What Changes

Behaviour the user sees:

- Rows before the cursor in the main-window item list (design 1a) are tagged **`DONE`** instead of `PASTED`. The current row keeps `ON CLIPBOARD`; rows after the cursor keep no tag.
- Styling is unchanged: same uppercase 10pt medium type, letter spacing and `doneTag` grey. Only the string changes.

Implementation:

- `MainWindowView.swift`: one string literal in `ItemRow`.
- `ClipboardQueue/README.md`: the design-fidelity list names `ON CLIPBOARD` / `DONE`.

`DONE` was chosen over `PASSED` (reads like a test result) and no tag (loses the at-a-glance distinction the design draws between finished and pending rows). It matches what the state means — the cursor has moved past the row — and the code already calls that state `isDone`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `queue-status-display`: "No surface promises paste interception" gains a scenario covering the item-list row tags.

## Impact

- Code: `MainWindowView.swift` only. `MenuBarView.swift` was checked and shows no per-row tag or paste wording.
- `lists.json` schema: unchanged.
- Permissions: no new prompt.
- Design fidelity: a further deliberate departure from the `pasted` tag in `Clipboard Queue.dc.html` frame 1a, under the existing `queue-status-display` justification. Layout, colour and type are untouched.

## Non-goals

- Detecting pastes, or tracking which items were actually pasted.
- Changing row colours, the done/pending distinction, or the current-row treatment.
- Renaming internal identifiers such as `AppStore.togglePaste()`; they are not user-visible.
- Editing the design handoff bundle in `clipboard-queue-app/`.
