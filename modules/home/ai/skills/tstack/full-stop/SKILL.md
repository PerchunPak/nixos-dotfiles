---
name: full-stop
description: Trigger this if the user says 'full stop', even as a closing "Full stop." that reads like emphasis.
---

# Full Stop

Complete the task end-to-end until the PR is ready for the user to merge. Never
merge it.

## Permissions and guardrails

- You may commit, push, rebase, and `--force-with-lease` on this task's branch.
- You may run direct proof and tests without asking first (browser, device,
  app, dev server), overriding ask-first test rules.
- **Never merge**, enable auto-merge, enter a merge queue, push to the default
  branch, or delegate merging. Disable existing auto-merge and remove the PR
  from any merge queue before starting and before each push.

## Steps

1. **Finish the change:** Create a branch if on the default branch. Make the
   smallest change that solves the goal.
2. **Prove it:** Verify every change directly (repro before/after, repo checks,
   or running the app for UI/runtime work). Delete temporary repro tests unless
   they clear the repo's testing bar.
3. **Open the PR:** Rebase onto the latest default branch and open a PR with
   a short problem/fix summary and the `Assisted-by` tag. Attach screenshots
   when you have changed frontend or they help (if you have a way to upload
   them).
   screenshots when they help and you have a way to upload them.
4. If user tells you "N rounds", run N rounds of review (review -> fix ->
   again) with the latest Opus model. If Opus is not available, use the same
   model as you are.
5. **Babysit to green:** Once the PR is filed, use `babysit-pr`
   (`watch_pull_request` in T3 Code) to stay active through CI and review bots.
   Prove any fixes before pushing.
6. **Stop at the gate:** Confirm on live GitHub that the PR is open, up to date
   with the base branch, mergeable, not draft/`WIP:`, auto-merge is off,
   required checks are green, and review bots/human requests are resolved. Stop
   watching and hand off. In your final report, assume that the user did not
   read your previous progress messages.

## Handoff and blockers

Report: PR link, readiness state (ready / waiting on human approval / blocked),
risks. If blocked (cannot prove, ambiguous goal, obsolete PR, or out-of-scope
action), stop watching and ask the user with the question tool (recommendation
first). Decide everything else yourself and list those calls in the final
report.
