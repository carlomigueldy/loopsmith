---
name: harness-evolve
description: >
  This skill should be used when the user asks to "evolve the harness",
  "improve the harness", "run a retrospective", "tune the agents",
  "harness-evolve", or after several loop sessions when the harness should
  learn from accumulated evidence. It analyzes session records, tunes
  instructions/agents/skills, and applies changes under a hybrid policy:
  safe tweaks auto-applied, structural changes proposed for approval.
metadata:
  version: "0.1.0"
---

# Harness Evolve (Self-Evolution Pass)

The harness rots like code: instructions go stale, agents encode assumptions about
model weaknesses that no longer exist, and new failure patterns appear that nothing
guards against. This skill is the maintenance loop for the loop itself. Run it every
5-10 loop sessions or whenever sessions feel inefficient.

## Step 1 — Gather evidence

Read, using `scout` for the heavy lifting:

- `PROGRESS.md` session records (goals vs completed, recurring blockers, risks)
- `feature_list.json` (features stuck in `blocked`, features that flipped back
  from `passing`, verification steps that keep failing)
- `git log` since the last evolution (revert commits, fix-the-fix chains)
- `.claude/harness/evolution-log.md` (what was already tried)
- Verifier verdicts recorded in evidence fields (systematic disagreements)

Evolve from evidence, never from vibes. Every change must cite the sessions or
records that motivated it.

## Step 2 — Diagnose

Attribute each recurring failure to a subsystem:

| Symptom | Likely subsystem | Typical fix |
|---|---|---|
| Agent guesses commands, wrong package manager | Instructions | Add/fix CLAUDE.md facts |
| Sessions spend long getting the app running | Environment | Fix init.sh |
| Sessions redo or contradict prior work | State | Improve PROGRESS.md discipline, handoff template |
| False `passing`, bugs found later | Feedback | Strengthen verification steps, tune verifier |
| Repeated overreach or half-finished work | Instructions/State | Tighten one-feature rule, smaller features |
| A domain keeps producing weak output | Crew | Design a specialized subagent (`design-subagent`) |
| A capability gap (e.g. no e2e tooling) | Tools | Search ecosystem via `find-skills` |

Also run the reverse check — simplification: for each existing harness component and
custom subagent, ask what evidence shows it still earns its context cost. Components
nobody's sessions ever exercised are candidates for removal (propose, don't auto-remove).

## Step 3 — Score against the rubric

Score the recent sessions with `references/evaluator-rubric.md` (0-2 per dimension:
correctness, verification, scope discipline, reliability, maintainability, handoff
readiness). Track scores over time in the evolution log — evolution should move these
numbers, otherwise revert the change at the next pass.

## Step 4 — Apply under the hybrid policy

**Auto-apply (safe tweaks)** — apply directly, log in the evolution log:

- Factual corrections and clarifications in CLAUDE.md (commands, paths, versions)
- init.sh fixes that keep it idempotent and green
- Strengthened verification steps for existing features
- PROGRESS.md / handoff template hygiene
- Prompt wording refinements inside existing `.claude/agents/` files

**Propose for approval (structural)** — present as a short report with diffs; apply
only on user approval:

- Creating or deleting subagents
- Installing external skills
- Removing any harness component or working rule
- Changing loop policy (feature granularity, parallelism, cost routing)
- Any edit that weakens verification or the feature-list immutability rule

Never auto-apply a change that reduces checking. Evolution must monotonically
preserve or strengthen the feedback subsystem.

## Step 5 — Record

Append to `.claude/harness/evolution-log.md`:

```markdown
### <date> — evolution pass <n>

- Evidence: <sessions/records cited>
- Diagnosis: <subsystem attributions>
- Rubric scores: <6 numbers, delta vs last pass>
- Auto-applied: <list>
- Proposed: <list + user decision>
- Watch next: <what should improve; revert criteria>
```

Commit with message `chore(harness): evolution pass <n>`.
