# Process

How a behaviour change goes from a request to a merged PR. It is Logbook's process, adapted to an app that only builds on a Mac. There is no agent pipeline and no backlog: the request is the input.

Docs, tooling and refactors that change no behaviour skip the OpenSpec steps (1, 6 and 7).

One change at a time, on a `feat/<change>` or `fix/<change>` branch from an up-to-date `main`. The OpenSpec change has the same name, in kebab-case.

Run all eight steps in one go, without pausing between them. The `openspec-*` skills say to stop after planning and to ask before each edit; this process overrides both. When the user asks only for a proposal, stop after step 1. Otherwise stop and ask only when:

- the outcome is ambiguous, or needs something `openspec/config.yaml` or a spec rules out
- a review finding is a real trade-off with no clear answer in the docs (fix the clear ones first)
- a check fails and you cannot find the cause
- the machine has no Swift, such as the Linux VM: see step 5

## Steps

1. **Propose**: `/openspec-propose` writes `openspec/changes/<change>/`. Every outcome in the request maps to a spec scenario.
1. **Apply**: `/openspec-apply-change` works the tasks, tests first. Done when every scenario has a passing test, or a hand check in the tasks where views have no tests, and `./run verify` passes.
1. **Review** the change since `main` with all three:
   - `/openspec-verify-change`: does the code match the specs, design and tasks?
   - `/ponytail:ponytail-review`: is it correct, safe, tested and minimal?
   - `/code-review`: does it follow the rules, and do what was asked?
1. **Fix** every finding, or give the reason in the retro. If a fix changes behaviour, update the change with `/openspec-update-change`. Rerun `./run verify`.
1. **Draft PR**: commit, push and open a draft PR. Without Swift, `./run verify` could not run in steps 2 and 4, so ask the user to run it on the Mac now, with the hand checks from the tasks. Fix what they report, and go on only when it passes.
1. **Archive**: `/openspec-archive-change` merges the spec deltas into `openspec/specs/`.
1. **Retro**: run `/ponytail:ponytail-debt`, then write `retrospectives/<change>.md` with five sections, "None" where there is nothing to report:
   - **Caught by review**: each finding and its fix, or why it was not fixed.
   - **Surprises**: each failed check or bug found while building, with its cause.
   - **Spec drift**: where the code had to differ from the proposal, and why.
   - **Shortcuts taken**: each `shortcut:` comment added, its limit and when to upgrade.
   - **Lessons**: what to do differently. A lesson that comes back means a rule is missing: fix `openspec/config.yaml` or this page in a `chore/` PR.
1. **PR**: commit the archive and the retro, push, complete the PR body and mark it ready. Squash-merge once `./run verify` has passed on the final code, in CI or on the Mac. Never merge on red.
