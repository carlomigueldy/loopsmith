---
name: harness-init
description: >
  This skill should be used when the user asks to "initialize the harness",
  "set up the harness", "harness this project", "bootstrap the agent harness",
  "run harness-init", or starts a new or existing project that should be built
  with the loopsmith workflow. It sets up the five harness subsystems
  (instructions, tools, environment, state, feedback) as repo artifacts,
  designs project-specific subagents, and discovers relevant skills.
metadata:
  version: "0.1.0"
---

# Harness Init (Initializer Agent)

Act as the initializer agent. The goal is NOT to build features — it is to build the
environment that makes every later coding session reliable and cheap. Do this once per
project; later sessions run the `harness-loop` skill.

The repo is the system of record: anything a future session cannot read from the repo
does not exist. Every artifact created here must be self-describing and readable by an
agent with zero memory of this session.

## Phase 0 — Audit

1. Run `pwd`, `git status`, and list the repo tree (2 levels deep).
2. Classify the project: new (empty/greenfield) or existing (has code).
3. For existing projects, detect: language(s), package manager, test runner, lint/type
   commands, CI config, existing CLAUDE.md/AGENTS.md, existing `.claude/agents/`.
   Use the `scout` agent for this exploration — it is cheap and read-only.
4. If a harness already exists (feature_list.json + PROGRESS.md present), stop and
   suggest `harness-loop` (to work) or `harness-evolve` (to improve the harness) instead.

## Phase 1 — Interview (only what cannot be inferred)

Ask the user only for what the audit could not determine:

- What is the target output? (spec, feature set, or "keep building what's here")
- What counts as production-grade for this project? (tests passing, e2e verified,
  deployed preview, lighthouse score, etc.)
- Any hard constraints (stack, style, budget, forbidden dependencies)?

## Phase 2 — Create the five subsystems

Create these files at the repo root. Exact templates are in
`references/templates.md` — read it before writing them.

1. **Instructions — `CLAUDE.md`**: a map, not a manual. Target ~100 lines: project
   purpose, stack + versions, startup command, verification commands, hard constraints,
   pointers to deeper docs. Never duplicate content that lives elsewhere in the repo.
   If a CLAUDE.md exists, merge — do not overwrite user content.
2. **Environment — `init.sh`**: installs dependencies, runs baseline verification,
   prints the start command. Idempotent. If verification fails at baseline, fixing
   the baseline becomes feature #1 in the feature list.
3. **State — `PROGRESS.md`**: current verified state + per-session records
   (goal, completed, verification run, evidence, commits, risks, next best action).
4. **State — `feature_list.json`**: decompose the target into small, end-to-end,
   user-visible features. Each entry: id, priority, area, title, user_visible_behavior,
   status (`not_started` | `in_progress` | `blocked` | `passing`), verification steps,
   evidence, notes. All start `not_started`. Later sessions may ONLY flip `status` and
   fill `evidence` — removing or weakening entries is unacceptable. JSON, not Markdown,
   precisely because it resists casual rewriting.
5. **Feedback — verification commands**: list exact commands in CLAUDE.md (test,
   lint, typecheck, build, e2e). If the project has no tests, add "create a minimal
   verification path" as a top-priority feature.

Commit the harness with message `chore: initialize loopsmith harness`.

## Phase 3 — Design the crew

Invoke the `design-subagent` skill. Based on the audit, propose 2-4 project-specific
subagents (e.g. a migration-safety checker for a DB-heavy repo, an a11y reviewer for a
frontend repo). Write them to `.claude/agents/`. Always keep the plugin's built-in
`scout` (cheap exploration) and `harness-verifier` (independent checking) — never
design a subagent that both implements and verifies the same work.

## Phase 4 — Discover skills

Invoke the `find-skills` skill. Search the ecosystem for skills matching the detected
stack and the feature list domains (e.g. testing, deployment, design systems). Present
candidates with install counts and provenance; install only what the user approves.

## Phase 5 — Handoff

End the session in a clean state:

- `init.sh` runs green (or the baseline fix is feature #1).
- CLAUDE.md, PROGRESS.md, feature_list.json committed.
- PROGRESS.md "next best action" points at the highest-priority feature.
- Tell the user: run `harness-loop` to start building.

## Cost posture (frugal)

Route work to the cheapest model that can do the step: `scout` (haiku) for all
exploration and file discovery; do synthesis and file authoring in the main session;
never spawn a subagent for something a single Grep/Read answers. Skip Phase 4 network
searches if the user is offline or declines.
