# Clipboard Queue

A macOS menu-bar app that holds an ordered list of text items and feeds them to the system clipboard one at a time. The product, the domain rules and the source layout are in `openspec/config.yaml`. `./run` alone lists every task.

## Conventions

Follow the engineering rules, loaded here from `docs/rules/`, and the steps in `docs/process.md` for every change. Say so before deviating.

If your tool does not expand the `@` lines below, open and read each of those files before you start.

@docs/rules/rules/core.md
@docs/rules/rules/security.md
@docs/rules/rules/testing.md
@docs/rules/rules/docs.md
@docs/rules/rules/swift.md
@docs/rules/rules/app.md
@docs/process.md

`docs/rules/` is vendored from github.com/prule/engineering-rules. **Never edit it here.** Change it upstream, then pull with `git subtree pull --prefix docs/rules https://github.com/prule/engineering-rules.git main --squash`.

Where these docs and the code disagree about what exists, follow the code, say so, and fix the doc in the same change. Where the code breaks a rule, point it out rather than copy it.

Never commit to `main`: use a `<type>/<slug>` branch, a PR and a squash-merge. A PR that adds or pulls `docs/rules/` gets a merge commit instead, because a squash loses the `git-subtree-split` line the next pull needs.

## Boundaries

- `AppStore` is the only thing that writes to `NSPasteboard`, and the app owns the clipboard only while running.
- Global hot keys use Carbon `RegisterEventHotKey`, which needs no Accessibility permission. Intercepting ⌘V is a deliberate non-goal.
- `clipboard-queue-app/` is the original design hand-off and the visual source of truth. Never edit it.

## Quality gates

- Lint, build and tests need macOS, and `uv` and `pnpm` installed. The pre-push hook and CI both run `./run verify`.
- When only Markdown or workflow files changed since `origin/main`, `./run verify` runs just the Markdown and OpenSpec checks ("Light checks" in `docs/rules/README.md`), and CI skips a Markdown-only pull request.
- The coverage gate leaves out the SwiftUI views, `Theme.swift` and `App.swift`, so keep logic out of them. After changing them, the hot keys or concurrency, check by running the app (`./run dev`).

## Releasing

release-please sets the version (`core.md`): each push to `main` opens or updates a release PR, and merging that PR bumps `Info.plist`, writes `CHANGELOG.md` and tags the release. Never bump the version by hand.

The bundle is ad-hoc signed, which is enough on the developer's own Mac. Before anyone else runs it, it needs a Developer ID signature and notarisation.

## Not yet aligned with the rules

Gaps to close, not choices; do not copy them.

- A hot key that can't be registered is only logged.
- Icon-only controls have no `accessibilityLabel`, and the window buttons are drawn, not standard.
- `AppStore` and `HotKeyCenter` are singletons.
