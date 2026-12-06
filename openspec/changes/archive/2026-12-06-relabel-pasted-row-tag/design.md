# Design

## Files

- Changed: `ClipboardQueue/Sources/ClipboardQueue/MainWindowView.swift` (`ItemRow` tag string `"pasted"` → `"done"`; `.textCase(.uppercase)` renders it `DONE`).
- Changed: `ClipboardQueue/README.md` (design-fidelity list).
- New: none. No dependency or build step added.

## Departure from the handoff design

Frame 1a tags finished rows `pasted`. That word asserts a paste happened, which the app cannot know. Like the other copy changes recorded under `queue-status-display`, the string is replaced while its element, font, tracking and colour (`Theme.doneTag`) stay exactly as designed.

## Testing

The tag is view-only; `AppStore` and the models do not change, so no Swift Testing case is added. `swift test` guards against regressions and the app is checked by building and running it.
