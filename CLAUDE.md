# Clipboard Queue

A macOS menu-bar app that holds an ordered list of text items and feeds them to the system clipboard one at a time. The user pastes the current item, then advances the queue themselves. The product, the domain rules and the source layout are in `openspec/config.yaml`.

## Commands

```bash
./run setup      # once per clone: registers .githooks (pre-commit formats, pre-push verifies)
./run verify     # lint, build "build/Clipboard Queue.app", test (the done-check)
./run test       # swift test (Swift Testing; a temporary save file, pasteboard and defaults)
./run format     # swift format in place
./run app        # build the .app (release; pass debug for a debug build)
./run coverage   # coverage/lcov.info
```

Done means `./run verify` passes, and a change to views, the popover, hot keys or concurrency has been checked by running the app (`open "ClipboardQueue/build/Clipboard Queue.app"`): none of those have automated tests. Agents never format code by hand: the pre-commit hook does it.

## Conventions

Follow the engineering constitution in `docs/constitution/`:

- `principles/README.md`: universal, always apply
- `patterns/README.md`: conditional, so check "when not to use this"
- `technologies/README.md`: the default stack
- `documentation/README.md`: what to document, and where
- `workflow/README.md`: how every task is carried out

Read the five index files at the start of any task that changes code or design. Open individual files when a decision depends on them. Say so before deviating.

`docs/constitution/` is vendored from github.com/prule/principles. **Never edit it here.** Change it upstream, then pull with `git subtree pull --prefix docs/constitution constitution main --squash`.

**Where these docs and the code disagree, the code is the truth about what exists.** If a path, command, name or convention described here doesn't match the code, follow the code, say so, and fix the doc in the same change. Rules are different: when code breaks a rule in the constitution or under Boundaries, point it out rather than copy it.

`openspec/` holds the specs and change proposals. Behaviour is specified before it's implemented. Git: never commit to `main`. Use a `<type>/<slug>` branch, Conventional Commits, a PR and a squash-merge. Exception: merge a PR that adds or pulls `docs/constitution/` with a merge commit, because a squash removes the `git-subtree-split` line that `git subtree pull` needs.

## Boundaries

Clipboard Queue follows `technologies/macos-native.md` as written: SwiftPM only (never an `.xcodeproj` or `xcodebuild`), Swift 6 mode, no third-party dependencies unless a proposal makes the case, thin views over a tested `AppStore`. What it adds here is in `openspec/config.yaml` (Conventions); the ones most easily got wrong:

- `AppStore` is the only thing that writes to `NSPasteboard`, and the app owns the clipboard only while running.
- Global hot keys use Carbon `RegisterEventHotKey`, which needs no Accessibility permission. Intercepting ⌘V is a deliberate non-goal.
- `clipboard-queue-app/` is the original design hand-off and the visual source of truth. It's reference only, so don't edit it.

## Quality gates

- Format and lint: swift-format (`.swift-format`), run by `./run lint` and the pre-commit hook
- Types: the Swift compiler, in Swift 6 language mode
- Tests and coverage: Swift Testing; `./run coverage` writes lcov
- Enforcement: the pre-push hook runs `./run verify`, which builds the bundle and runs the tests. There is no CI, because every check needs macOS (`technologies/quality-gates.md`)
- Static analysis: skipped, because the SonarQube server has no Swift analyser
- Dependencies: Renovate. There are none today; if one is added, check its pull requests out and run `./run verify` before you merge them

## Releasing

Unsigned for distribution: the bundle is ad-hoc signed, which is enough on the developer's own Mac. Before anyone else runs it, add a Developer ID signature and notarisation (`technologies/macos-native.md`).

## Deviations from the constitution

None. A native SwiftUI app with no CI and no e2e suite is the constitution's default for a macOS-only tool (`technologies/macos-native.md`).
