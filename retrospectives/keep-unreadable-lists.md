# Retro: keep-unreadable-lists

An unreadable `lists.json` is now kept instead of overwritten, and failed saves are shown. PR: [#23](https://github.com/prule/clipboard-queue/pull/23).

The three reviews were done in one pass by the agent that wrote the change, not by separate review agents.

## Caught by review

- The README's restore command replaces any lists made since the damaged file was set aside, and didn't say so. Fixed: it now does.
- `LoadFailure` was `Equatable` for no reason. Removed.

## Surprises

- Two existing tests stopped compiling when `loadLists()` began to throw, because `#require` needs its own `try` inside. Fixed.
- The bug broke a promise already in the `starter-content` spec. No scenario covered a file that exists but can't be read, so no test did either.

## Spec drift

- Task 2.1 expected all its tests to fail on the old code. The one for saving again after a failure passed, because the old code also wrote every list on each change. It stays, to protect that.

## Shortcuts taken

None.

## Lessons

- For each file the app reads, specify three cases: missing, readable and unreadable.
- `AppStore` and its tests run on Linux in a Swift container, with small stand-ins for AppKit, SwiftUI and Combine. That proved the tests fail first and pass after, before the Mac check. The stand-ins are not in the repo; add them if the next change needs them too.
