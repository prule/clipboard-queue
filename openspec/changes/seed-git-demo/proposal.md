# Seed a Git demo list instead of quotations

## Why

The starter list is what a new user sees first and what the README and blog screenshots show. Eight quotations prove the queue works, but they don't show what the app is *for*: feeding prepared commands into a live demo. The screenshot people actually saw was worse still, a hand-made list of `A`, `B`, `C`.

## What Changes

On a **fresh install** the app seeds one list, `Git demo`, holding eight Git commands (init a repo, commit, branch, commit, show the graph), cursor at item 01. It replaces `Sample quotes`.

The privacy rule stays: no `@`, no digits, no names, nothing that reads as personal or financial data. The first paste stays harmless, because an item carries no trailing newline: a pasted command sits at the prompt until the user presses Return, and every command only touches a new `demo` folder.

Existing installs are not touched (`lists.json` is never re-seeded). Not breaking: content only.

## Capabilities

### Modified Capabilities

- `starter-content`: the starter list is a short command demo, not quotations.

## Impact

`Seed` in `Models.swift`, the seed tests, `README.md` and `ClipboardQueue/README.md`, and the main-window screenshot `docs/images/main-window.webp` (retaken on a Mac).
