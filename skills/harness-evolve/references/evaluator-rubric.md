# Evaluator Rubric

Score each dimension 0-2. Total /12. Score sessions, not vibes: every score must
point at a PROGRESS.md record, feature entry, diff, or command output.

| # | Dimension | 0 | 1 | 2 |
|---|-----------|---|---|---|
| 1 | Correctness | Feature does not match target behavior | Mostly matches, edge cases missed | Matches user_visible_behavior exactly |
| 2 | Verification | Checks skipped or claimed without evidence | Unit-level checks only | All verification steps run end-to-end, evidence recorded |
| 3 | Scope discipline | Touched unrelated areas / multiple features | Minor drift | Stayed within the one selected feature |
| 4 | Reliability | Breaks on restart or re-run | Works but fragile | Survives restart, re-run, and init.sh from scratch |
| 5 | Maintainability | Next session must reverse-engineer | Understandable with effort | Clear code + docs, obvious to next session |
| 6 | Handoff readiness | Next session cannot continue from repo alone | Partial handoff | PROGRESS.md + commits alone are sufficient |

Conclusions: 10-12 Accept · 6-9 Revise · 0-5 Block.

## Tuning the evaluator (important)

Out of the box, model evaluators identify issues and then talk themselves into
approving anyway. Tune it:

1. Score a completed batch of sessions with this rubric.
2. Compare against the user's own judgment of the same sessions.
3. Where they diverge, make the pass/fail criteria in the divergent row concrete
   and binary (name the exact command, the exact observable result).
4. Re-run and check alignment. Repeat until stable — expect 3-5 rounds.
5. Record every rubric change in the evolution log.
