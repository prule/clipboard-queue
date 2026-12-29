# Clipboard Queue

A macOS menu-bar app that holds ordered lists of text and feeds them to the
clipboard one item at a time. Paste the current item anywhere, press `⌃⌥→`,
and the next item is on the clipboard — so you can walk a list into a form,
a chat, or a document without switching back and forth to copy each line.

![The Clipboard Queue main window: the eight-command Git demo list with item 1, git init demo && cd demo, on the clipboard, Next item / Back / Skip / Reset controls, and the queue progress bar](docs/images/main-window.webp)

- **Explicit advance.** You move the queue with `⌃⌥→` / `⌃⌥←`, the menu-bar
  popover, or the main window. The app never watches for pastes and needs no
  Accessibility permission.
- **Steps aside when you copy.** Copying something of your own parks the
  queue in place; resume when you're ready.
- **Lists you control.** Several lists, edited one item per line, optionally
  grown by capturing what you copy. Stop or loop at the end.

Native SwiftUI + AppKit, macOS 14 or later, no third-party dependencies.

## Why use it

Anything you'd otherwise type live, in order, in front of people.

**Live coding demos.** Typing commands on stage is slow and error-prone: one
typo and you're debugging in front of the room instead of telling the story.
Prepare the commands beforehand as a list, and during the demo each step is
`⌘V`, then `⌃⌥→` to load the next one. You still decide when each command
runs — a pasted item carries no newline, so nothing executes until you press
Return, which leaves you a moment to explain what it's about to do.

**Screen recordings and tutorials.** Viewers don't want to watch you type,
make a mistake, backspace and try again. With the steps queued up, the
recording shows each command arriving whole and correct, so it's shorter,
cleaner and needs less editing. If you lose your place, `⌃⌥←` steps back and
clicking a row jumps straight to it.

### Example: a Git demo

Create a list called `Git demo` and paste this into **Edit items**, one
command per line:

```text
git init demo && cd demo
echo "# Demo" > README.md
git add README.md
git commit -m "First commit"
git switch -c feature/greeting
echo "Hello" >> README.md
git commit -am "Add greeting"
git log --oneline --graph --all
```

On stage, focus the terminal and alternate `⌘V`, Return, `⌃⌥→` — or click
**Next item** in the menu-bar popover between steps. The counter in the menu bar
(`3/8`) shows how far through you are at a glance. If you copy something else
mid-demo, say a URL from the browser, the queue parks instead of overwriting
it. Press `⌃⌥→` (or click **Resume**) and the same step goes back on the
clipboard, so nothing is skipped. To skip a step on purpose, use **Skip** in
the window or `→` in the popover.

Each item is a single line, so put a multi-line snippet on one line (join
shell commands with `&&` or `;`), or split it into several items.

## Quick start

Requires macOS 14+ and the Xcode Command Line Tools (`xcode-select --install`);
Xcode itself is not needed.

```bash
./run dev
```

The app lives in the menu bar (`▤ 1/8`); `⌃⌥C` opens the main window. On
launch it puts the current item on your clipboard, replacing what you had
copied. A first launch creates a `Git demo` list; lists are saved to
`~/.clipboardqueue/lists.json`.

Run `./run setup` once per clone to enable the git hooks, and `./run verify`
to lint, build the app and run the tests with the coverage gate. The checks
also need [uv](https://docs.astral.sh/uv/) and [pnpm](https://pnpm.io/). The
tests use a temporary save file and a private pasteboard, so they don't touch
your lists or clipboard. The `pre-commit` hook formats the staged Swift files.
The `pre-push` hook runs `./run verify`, and so does CI on each pull request.

`./run install-macos` pulls, builds and installs the app into `~/Applications`.

## Start over

The starter list is created only when no lists file exists, so an existing
install keeps its own lists. To see the starter list again, quit the app and
move your lists aside:

```bash
osascript -e 'quit app "Clipboard Queue"'; mv ~/.clipboardqueue/lists.json ~/.clipboardqueue/lists.json.bak
```

Then relaunch with `./run dev`. To get your lists back, quit again and restore
the file:

```bash
osascript -e 'quit app "Clipboard Queue"'; mv ~/.clipboardqueue/lists.json.bak ~/.clipboardqueue/lists.json
```

Quit first both times: the app saves on every change and would write over the
file.

If `lists.json` can't be read, for example after a typo in a hand edit, the app
renames it to `lists.unreadable.json`, starts with the starter list and tells
you where the file is. Repair that file, then quit the app and put it back. This
replaces the lists the app has now, so copy out anything you added since:

```bash
osascript -e 'quit app "Clipboard Queue"'; mv ~/.clipboardqueue/lists.unreadable.json ~/.clipboardqueue/lists.json
```

## Repository layout

| Path                                           | What it is                                                                                                                                                                                                  |
| ---------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [`ClipboardQueue/`](ClipboardQueue/)           | The app: SwiftPM package, sources, tests, and `build.sh`, which `./run build` calls. Its [README](ClipboardQueue/README.md) has the full feature list, shortcuts and deliberate deviations from the design. |
| [`openspec/`](openspec/)                       | [OpenSpec](https://github.com/Fission-AI/OpenSpec) specs for app behaviour, archived changes, and project conventions (`config.yaml`).                                                                      |
| [`clipboard-queue-app/`](clipboard-queue-app/) | The Claude Design handoff bundle the UI was built from — the visual source of truth.                                                                                                                        |
| [`docs/`](docs/)                               | Notes and README images, e.g. [why devcontainers can't build this app](docs/development-environments.md).                                                                                                   |
| [`.githooks/`](.githooks/)                     | `pre-commit` formats staged Swift files; `pre-push` runs `./run verify`, as CI does.                                                                                                                        |
| [`docs/rules/`](docs/rules/)                   | The engineering rules, vendored from [prule/engineering-rules](https://github.com/prule/engineering-rules). Don't edit them here.                                                                           |
| [`AGENTS.md`](AGENTS.md)                       | Instructions for coding agents: conventions, boundaries, quality gates.                                                                                                                                     |

## Contributing

Behaviour changes go through OpenSpec, in the steps in
[`docs/process.md`](docs/process.md). Logic changes in `AppStore` or the models need tests; views,
the popover and hot keys are checked by running the app. Conventions are in
[`openspec/config.yaml`](openspec/config.yaml).
