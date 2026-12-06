# Clipboard Queue

[![Test](https://github.com/prule/clipboard-queue/actions/workflows/test.yml/badge.svg)](https://github.com/prule/clipboard-queue/actions/workflows/test.yml)

A macOS menu-bar app that holds ordered lists of text and feeds them to the
clipboard one item at a time. Paste the current item anywhere, press `⌃⌥→`,
and the next item is on the clipboard — so you can walk a list into a form,
a chat, or a document without switching back and forth to copy each line.

![The Clipboard Queue main window: a three-item list with item 3 on the clipboard, Next item / Back / Skip / Reset controls, and the queue progress bar](docs/images/main-window.webp)

- **Explicit advance.** You move the queue with `⌃⌥→` / `⌃⌥←`, the menu-bar
  popover, or the main window. The app never watches for pastes and needs no
  Accessibility permission.
- **Steps aside when you copy.** Copying something of your own parks the
  queue in place; resume when you're ready.
- **Lists you control.** Several lists, edited one item per line, optionally
  grown by capturing what you copy. Stop or loop at the end.

Native SwiftUI + AppKit, macOS 14 or later, no third-party dependencies.

## Quick start

Requires macOS 14+ and the Xcode Command Line Tools (`xcode-select --install`);
Xcode itself is not needed.

```bash
cd ClipboardQueue
```

```bash
./build.sh
```

```bash
open "build/Clipboard Queue.app"
```

The app lives in the menu bar (`▤ 1/8`); `⌃⌥C` opens the main window. On
launch it puts the current item on your clipboard, replacing what you had
copied. A first launch creates a `Sample quotes` list; lists are saved to
`~/.clipboardqueue/lists.json`.

Run the tests with `swift test` in `ClipboardQueue/`. They use a temporary
save file and a private pasteboard, so they don't touch your lists or
clipboard. CI runs the build and tests on every pull request.

## Repository layout

| Path | What it is |
|---|---|
| [`ClipboardQueue/`](ClipboardQueue/) | The app: SwiftPM package, sources, tests, `build.sh`. Its [README](ClipboardQueue/README.md) has the full feature list, shortcuts and deliberate deviations from the design. |
| [`openspec/`](openspec/) | [OpenSpec](https://github.com/Fission-AI/OpenSpec) specs for app behaviour, archived changes, and project conventions (`config.yaml`). |
| [`clipboard-queue-app/`](clipboard-queue-app/) | The Claude Design handoff bundle the UI was built from — the visual source of truth. |
| [`docs/`](docs/) | Notes and README images, e.g. [why devcontainers can't build this app](docs/development-environments.md). |
| [`.github/workflows/`](.github/workflows/) | CI: builds the app and runs `swift test` on macOS. |

## Contributing

Behaviour changes go through OpenSpec: propose a change, update the specs,
then implement. Logic changes in `AppStore` or the models need tests; views,
the popover and hot keys are checked by running the app. Conventions are in
[`openspec/config.yaml`](openspec/config.yaml).
