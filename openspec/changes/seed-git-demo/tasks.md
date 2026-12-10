# Tasks — seed a Git demo list

## 1. Seed

- [x] 1.1 In `Models.swift`, replace `Seed.quotes` with `Seed.gitDemo` (the eight commands) and name the list `Git demo`.
- [x] 1.2 Update `ModelsTests` and `AppStoreTests` for the new name and items.

## 2. Docs

- [x] 2.1 `README.md` and `ClipboardQueue/README.md` name the `Git demo` list; `openspec/config.yaml` describes the departure from the mock's seed data.

## 3. Verify on a Mac

- [ ] 3.1 `./run verify` passes.
- [ ] 3.2 Fresh start: quit the app, move `~/.clipboardqueue/lists.json` aside, relaunch. The sidebar shows `Git demo · 8 items`, every row fits without truncation, and `pbpaste` returns `git init demo && cd demo`.
- [ ] 3.3 Advance to item 03, take the main-window screenshot, and replace `docs/images/main-window.webp`.
