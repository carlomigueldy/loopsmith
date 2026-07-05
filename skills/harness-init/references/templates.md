# Harness File Templates

Copy these templates and adapt commands, paths, and names to the audited project.

## CLAUDE.md (map, not manual — target ~100 lines)

```markdown
# <Project Name>

<One-paragraph purpose. What this is, who it is for.>

## Stack

- <language + version>
- <framework + version>
- Package manager: <npm|pnpm|yarn|pip|uv|cargo|...> (never use any other)

## Startup

- First run: `./init.sh`
- Dev server: `<command>`

## Verification (run before marking anything done)

- Tests: `<command>`
- Lint: `<command>`
- Types: `<command>`
- Build: `<command>`
- Full check: `<command that runs all of the above>`
- End-to-end: <how to verify as a real user — browser tools, curl flows, CLI runs>

## Working rules

1. Read PROGRESS.md and feature_list.json before writing any code.
2. Work on exactly ONE feature at a time (the highest-priority non-passing one).
3. A feature is `passing` only after its verification steps pass end-to-end and
   evidence is recorded in feature_list.json. Unit tests alone are not evidence.
4. Never remove or weaken entries in feature_list.json.
5. Commit small, descriptive commits. Leave the repo mergeable at session end.
6. Update PROGRESS.md before ending the session.

## Hard constraints

- <non-negotiables: security rules, style rules, forbidden deps>

## Deeper docs

- <docs/architecture.md, docs/decisions/, etc. — link, do not inline>

## Crew

- Subagents live in `.claude/agents/`. Use `scout` for exploration,
  `harness-verifier` before marking features passing.
```

## init.sh

```bash
#!/usr/bin/env bash
set -euo pipefail

INSTALL_CMD="<npm install>"
VERIFY_CMD="<npm test>"
START_CMD="<npm run dev>"

echo "== loopsmith init =="
echo "Directory: $(pwd)"

echo "== Installing dependencies =="
$INSTALL_CMD

echo "== Baseline verification =="
if $VERIFY_CMD; then
  echo "Baseline: GREEN"
else
  echo "Baseline: RED — fix the baseline before any feature work." >&2
  exit 1
fi

echo "== Start command =="
echo "$START_CMD"
if [ "${RUN_START_COMMAND:-0}" = "1" ]; then
  $START_CMD
fi
```

## PROGRESS.md

```markdown
# Progress Log

## Current verified state

- Repository root: <path>
- Startup: `./init.sh`
- Verification: `<full check command>`
- Highest-priority unfinished feature: <id — title>
- Current blocker: <none | description>

## Session record

### <date> — session <n>

- Goal: <planned>
- Completed: <actual>
- Verification run: <commands + results>
- Evidence recorded: <feature ids flipped to passing, evidence summary>
- Commits: <hashes + messages>
- Known risks: <what might be broken>
- Next best action: <where the next session starts>
```

## feature_list.json

```json
{
  "project": "<name>",
  "definition_of_done": "<what production-grade means for this project>",
  "features": [
    {
      "id": "F001",
      "priority": 1,
      "area": "<area>",
      "title": "<short title>",
      "user_visible_behavior": "<what a user sees when this works>",
      "status": "not_started",
      "verification": [
        "<step 1 — as a real user would do it>",
        "<step 2>",
        "<expected observable result>"
      ],
      "evidence": "",
      "notes": ""
    }
  ]
}
```

Rules encoded with the file:

- Statuses: `not_started`, `in_progress` (max ONE at a time), `blocked` (needs a
  documented reason in notes), `passing` (verification passed, evidence recorded).
- Coding sessions may only flip `status` and fill `evidence`/`notes`. It is
  unacceptable to remove or edit feature definitions or verification steps —
  that hides missing or buggy functionality.

## session-handoff.md (optional, for long sessions)

```markdown
# Session handoff

- Currently verified: <what is confirmed working, and how>
- Changes this session: <code/infra changed>
- Still broken or unverified: <known issues, risky areas>
- Next best action: <do this first; do NOT touch <area> because <reason>>
- Commands: startup `<cmd>` · verify `<cmd>` · debug `<cmd>`
```

## clean-state-checklist.md

```markdown
# Clean state checklist (run before ending every session)

- [ ] `./init.sh` still runs green
- [ ] Full verification command still passes
- [ ] PROGRESS.md updated with this session's record
- [ ] feature_list.json matches reality (no false `passing`)
- [ ] No half-finished work left uncommitted or undocumented
- [ ] Next session can continue from repo artifacts alone
```
