---
name: design-subagent
description: >
  This skill should be used when the user asks to "design a subagent",
  "create an agent for this project", "add a specialized agent", or when
  harness-init or harness-evolve determines the project needs a
  project-specific crew member. It designs scoped subagents with
  cost-tiered model routing and writes them to .claude/agents/.
metadata:
  version: "0.1.0"
---

# Design Subagent

Design subagents for the project the harness lives in — not generic helpers. A subagent
earns its place only if it has a scoped job, a cheap-enough model tier, and a reason a
plain tool call cannot do the job. When in doubt, do not create the agent.

## Design rules

1. **One job.** Name the single task the agent performs and the single output format
   it returns. "Helps with the backend" is not a job; "checks Alembic migrations for
   destructive operations and reports them by severity" is.
2. **Separate maker from checker.** Never give one agent both implementation and
   verification of the same work. Checkers get read-only tools.
3. **Least privilege.** List only the tools the job needs. Explorers and reviewers:
   `["Read", "Grep", "Glob"]` (+ `Bash` read-only commands if justified). Only makers
   get `Write`/`Edit`.
4. **Frugal model routing.** Pick the cheapest tier that can do the job:
   - `haiku` — exploration, file discovery, log summarization, checklist-style checks
   - `sonnet` — implementation, refactoring, test writing
   - `inherit` — verification verdicts and security-sensitive review (quality is the
     point; matching the session's model keeps checker ≥ maker)
   - `opus` — only for architectural planning where mistakes are expensive
5. **Context discipline.** Instruct every agent to return summaries and verdicts,
   never full file dumps. The parent session's context is the scarcest resource.
6. **Description = trigger.** The frontmatter description must state when to invoke
   the agent and include 1-2 `<example>` blocks. Boring and specific beats clever.

## Process

1. Identify the need from evidence: recurring failure domain (from harness-evolve),
   detected stack risk (from harness-init audit), or explicit user request.
2. Draft the agent file using the format in `references/agent-format.md`.
3. Check overlap: if an existing agent in `.claude/agents/` or the plugin's built-ins
   (`scout`, `harness-verifier`) already covers ≥70% of the job, extend it instead.
4. Write to `.claude/agents/<name>.md` in the project (structural change — under the
   hybrid evolution policy, get user approval when invoked from harness-evolve).
5. Register the crew: add one line per agent to CLAUDE.md's Crew section (name, job,
   when the loop should dispatch it).
6. Before designing from scratch, check the ecosystem: run the `find-skills` skill —
   an installed skill plus a thin agent wrapper often beats a hand-rolled prompt.

## Common archetypes

- **Domain checker** (`inherit`, read-only): migrations safety, a11y review,
  API-contract drift, security lint of diffs.
- **Explorer** (`haiku`, read-only): scoped codebase questions, dependency audits,
  log triage. Usually the built-in `scout` suffices — specialize only if the domain
  needs vocabulary (e.g. a Unity scene explorer).
- **Fixture maker** (`sonnet`): test data, storybook stories, seed scripts.
- **Integrator** (`sonnet`, worktree isolation): parallel feature implementation
  dispatched by harness-loop.
