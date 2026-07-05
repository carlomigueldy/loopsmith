---
name: harness-loop
description: >
  This skill should be used when the user says "run the loop", "harness-loop",
  "continue the build", "next feature", "keep building", or starts a coding
  session in a project that has a loopsmith harness (feature_list.json and
  PROGRESS.md present). It runs one disciplined increment: get bearings, pick
  one feature, implement, independently verify, commit, and leave clean state.
metadata:
  version: "0.1.0"
---

# Harness Loop (Coding Agent)

Act as the coding agent for one increment. Assume zero memory of previous sessions —
everything needed is in the repo. Do not attempt to one-shot the project; the loop's
power is incremental progress with verified clean state after every session.

## Step 1 — Get bearings (always, before any code)

1. `pwd`; read `PROGRESS.md`, `feature_list.json`; `git log --oneline -15`.
2. Run `./init.sh` (or the documented verification command). If the baseline is RED,
   fixing the baseline IS this session's task — do not start a feature on a broken base.
3. Run one basic end-to-end smoke check as a real user would (browser, CLI, curl flow)
   to catch undocumented breakage.

## Step 2 — Select exactly one feature

Choose the highest-priority feature with status `not_started` (or resume the single
`in_progress` one). Set it `in_progress`. Never have two features in progress.
If the user asked for something not in the list, add it as a new feature entry first —
the list is the single source of truth for scope.

## Step 3 — Plan cheap, implement focused

- For anything needing repo exploration, dispatch the `scout` agent with a narrow
  question and let it return a summary — do not stream whole files into this context.
- Plan the change in a few sentences in-context. Only escalate to a heavyweight
  planning pass for genuinely cross-cutting changes.
- Implement only what the selected feature requires. Overreach is the primary failure
  mode: if you notice adjacent problems, record them as new feature entries instead of
  fixing them now.

## Step 4 — Verify with a separate checker

1. Run the project's verification commands (tests, lint, types, build).
2. Execute the feature's `verification` steps end-to-end, as a human user would.
3. Dispatch the `harness-verifier` agent with: the feature entry, the diff
   (`git diff`), and the command outputs. The maker never grades its own work.
4. Only when the verifier returns PASS: set status `passing` and record concrete
   evidence (commands run, observed results, screenshots/paths) in `evidence`.
5. On FAIL: fix and re-verify, or set `blocked` with a documented reason. Never argue
   a feature into `passing` — a false passing entry poisons every future session.

## Step 5 — Leave clean state

- Commit with a descriptive message; the repo must be mergeable.
- Update `PROGRESS.md`: completed, verification run, evidence, commits, risks,
  next best action.
- If context is running low mid-feature, stop early and write a handoff note rather
  than leaving half-implemented, undocumented work.

## Parallel work

When the user asks for parallel features, isolate each worker in its own git worktree
(`isolation: "worktree"` on the subagent, or `git worktree add`). One feature per
worktree; merge only after verification passes. Do not parallelize features that touch
the same files.

## Cost posture (frugal)

- `scout` (haiku) for all exploration, log-reading, and doc lookup.
- Implement in the main session; do not spawn an implementation subagent unless
  parallelism or isolation demands it.
- `harness-verifier` runs on `inherit` — spend model quality on checking, not
  re-explaining. Verification is the one step never skipped to save tokens: a wrong
  `passing` status costs far more than the check.
- Re-read only the files touched; rely on scout summaries and PROGRESS.md otherwise.

## Escalation

Stop and ask the user when: the feature list conflicts with the codebase reality, a
hard constraint in CLAUDE.md must be violated to proceed, or the same feature fails
verification 3 times. Record the situation in PROGRESS.md before asking.
