# Retro: about-and-feedback

About now names the commit the app was built from, and `Send Feedback…` posts to the shared Google Form. PR: [#24](https://github.com/prule/clipboard-queue/pull/24).

The three reviews were done in one pass by the agent that wrote the change, not by separate review agents.

## Caught by review

- "Thanks, your feedback was sent." stayed up while a second message was being typed, as if it were about that one. Fixed: it goes once there is new text.

## Surprises

- `openspec archive` gives each new spec a placeholder purpose, and `validate --strict` accepts it. Both were filled in by hand.

## Spec drift

None.

## Shortcuts taken

None.

## Lessons

- After archiving a change that adds a capability, replace the `TBD` purpose in its new spec.
- The Linux container, with stand-ins for the Apple frameworks, was used for a second change. It covers logic only: views, menus and `build.sh` still wait for the Mac check. The stand-ins are still not in the repo.
