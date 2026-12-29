---
name: full-send
description: Trigger this if the user says 'full send'.
---

# Full Send

Complete the task end-to-end unattended, from current state to a merged PR.
Only assume this autonomy when the user explicitly says "full send".

## Permissions granted

- Merge the PR once the merge gate passes.
- Merge `main` into this branch instead of rebasing.
- Run whatever direct proof or tests the change needs without asking first
  (including browser, simulator/device, app, or dev-server checks). This
  overrides ask-first test rules, not repo rules on *how* to test or what
  permanent CI tests to keep.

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
4. If user tells you "N rounds", run N rounds of review (review -> fix ->
   again) with the latest Opus model. If Opus is not available, use the same
   model as you are.
5. **Babysit to green:** Once the PR is filed, use `babysit-pr`
   (`watch_pull_request` in T3 Code) to stay active through CI and review bots.
   Prove any fixes before pushing.
6. **Merge:** When the merge gate passes, merge via the repo's normal method
   (never `--admin`). If a merge queue or auto-merge is used, wait until GitHub
   shows the PR as merged.
7. **Report:** Share the PR link and decisions made. In your final report,
   assume that the user did not read your previous progress messages.

## Merge gate

All true on the latest commit:

- Required checks are green and review bots (if any) finished (each finding
  fixed or dismissed with a reason; ignore bot "needs human review" stamps if
  confident).
- No human review still requests changes.
- Branch is up to date with the default branch and mergeable (`BEHIND` or
  `DIRTY` means rebase and re-verify).

## Asking the user

If blocked (cannot prove, ambiguous goal, obsolete PR, or
out-of-scope action), stop watching and ask the user with the question tool
(recommendation first). Decide everything else yourself and list those calls in
the final report.
