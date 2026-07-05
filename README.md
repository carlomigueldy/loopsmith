# loopsmith

A self-evolving agent harness template for Claude Code and Cowork. It turns any
project — new or existing — into a reliable environment for long-running,
production-grade agentic development at frugal token cost.

Grounded in harness engineering (instructions / tools / environment / state /
feedback as repo artifacts) and loop engineering (automations, worktrees, skills,
sub-agents, external state). Key references: Anthropic's effective harnesses for
long-running agents, OpenAI's harness engineering, walkinglabs' Learn Harness
Engineering, Addy Osmani's Loop Engineering, and vercel-labs' find-skills.

## How it works

```
harness-init  ──▶  repo artifacts        ──▶  harness-loop (repeat)  ──▶  harness-evolve
(once)             CLAUDE.md, init.sh         one feature per session      every 5-10 sessions:
audit project      feature_list.json          maker implements             learn from evidence,
interview user     PROGRESS.md                harness-verifier checks      tune files & crew,
design crew        .claude/agents/*           commit + clean state         auto-apply safe tweaks,
discover skills                                                            propose structural ones
```

The repo is the system of record: every session starts with zero memory and gets its
bearings entirely from committed artifacts.

## Components

**Skills**

- `harness-init` — initializer agent: audits the project, creates the five harness
  subsystems as files, designs the subagent crew, discovers ecosystem skills
- `harness-loop` — coding agent: bearings → one feature → implement → independent
  verification → commit → clean state
- `harness-evolve` — self-evolution: diagnoses recurring failures from session
  evidence, scores sessions against a rubric, applies changes under the hybrid policy
- `design-subagent` — creates scoped, cost-tiered project subagents in `.claude/agents/`
- `find-skills` — discovers and vets skills from the open ecosystem (`npx skills`)

**Agents**

- `scout` (haiku, read-only) — cheap exploration; keeps file dumps out of main context
- `harness-verifier` (inherit, read-only + bash) — adversarial checker; every
  `passing` flip and merge goes through it

**Hooks**

- `SessionStart` — prints harness state (verified state, feature counts, next feature,
  recent commits) so sessions start with bearings; silent in non-harness projects
- `Stop` — clean-state gate: blocks finishing with unrecorded progress, unverified
  `passing` flips, or uncommitted work

## Policies

- **Evolution (hybrid):** safe tweaks (instruction fixes, stronger verification,
  template hygiene) auto-apply and are logged in `.claude/harness/evolution-log.md`;
  structural changes (new/removed agents, installed skills, loop policy) require
  approval. Nothing that weakens verification is ever auto-applied.
- **Cost (frugal):** cheapest model that can do the step — haiku for exploration,
  sonnet for implementation, inherit for verification, opus only for expensive-to-get-wrong
  planning. Verification is never skipped to save tokens.

## Setup

No environment variables. `find-skills` needs Node (`npx`) and network access.
The SessionStart hook uses bash and (optionally) python3 for feature stats; it
degrades gracefully without them.

## Usage

1. In any project: "set up the harness" → runs `harness-init`
2. Each work session: "run the loop" → runs `harness-loop`
3. Periodically: "evolve the harness" → runs `harness-evolve`
4. Anytime: "is there a skill for X" / "design a subagent for X"
