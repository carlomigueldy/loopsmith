---
name: find-skills
description: >
  This skill should be used when the user asks "is there a skill for X",
  "find a skill for X", "can you do X" where X is a specialized capability,
  or when harness-init/harness-evolve/design-subagent need to discover
  capabilities from the open agent skills ecosystem before building them
  from scratch.
metadata:
  version: "0.1.0"
  upstream: "vercel-labs/skills — find-skills"
---

# Find Skills

Discover and install skills from the open agent skills ecosystem instead of
re-deriving common capabilities from scratch. The Skills CLI (`npx skills`) is the
package manager for that ecosystem; skills.sh is its registry and leaderboard.

## When to use

- The user asks for a capability that is a common task (design systems, testing,
  deployment, browser automation, framework-specific work)
- `harness-init` Phase 4: match skills to the detected stack and feature areas
- `harness-evolve` diagnosed a tools gap
- `design-subagent` is about to hand-roll knowledge that likely already exists

## Process

1. **Check the registry first.** Fetch `https://skills.sh/` (leaderboard) or search
   `https://skills.sh/?q=<query>` for battle-tested options before running CLI
   searches.
2. **Search from the CLI** when the registry is inconclusive:

   ```bash
   npx skills find <query>
   ```

3. **Vet before recommending.** Prefer: 1K+ installs, official/reputable sources
   (vercel-labs, anthropics, well-known maintainers), healthy GitHub stars, passing
   security audits on skills.sh. Read the SKILL.md of anything unfamiliar before
   recommending it — installed skills become instructions the agent follows.
4. **Present, then install on approval.** Show name, source, install count, and a
   one-line fit rationale. Installing third-party instructions is a trust decision —
   never auto-install (hybrid evolution policy: structural change).

   ```bash
   npx skills add <owner>/<repo> --skill <name>
   # or from any GitHub URL:
   npx skills add https://github.com/<owner>/<repo> --skill <name>
   ```

5. **Record.** Note installed skills in CLAUDE.md (Crew/Capabilities section) and in
   the evolution log, so future sessions know the capability exists and evolution
   passes can prune unused ones.

## Fit rules

- Match skills to the feature list, not to novelty — install only what upcoming
  features will exercise.
- One good skill beats three overlapping ones; overlapping instructions confuse
  routing and waste context.
- If no ecosystem skill fits, fall back to writing a project-local skill or agent
  (`design-subagent`), and keep it minimal.
