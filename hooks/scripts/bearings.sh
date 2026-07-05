#!/usr/bin/env bash
# loopsmith SessionStart hook: surface harness state so the session starts with bearings.
# No-op (silent) in projects without a loopsmith harness.
set -u

ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
FL="$ROOT/feature_list.json"
PG="$ROOT/PROGRESS.md"

[ -f "$FL" ] || exit 0

echo "== loopsmith harness detected =="

if [ -f "$PG" ]; then
  echo "-- PROGRESS.md: current verified state --"
  sed -n '/[Cc]urrent verified state/,/^## /p' "$PG" | head -20
fi

if command -v python3 >/dev/null 2>&1; then
  python3 - "$FL" <<'PY' 2>/dev/null
import json, sys
d = json.load(open(sys.argv[1]))
fs = d.get("features", [])
c = {}
for f in fs:
    c[f.get("status", "?")] = c.get(f.get("status", "?"), 0) + 1
print("-- feature_list.json --")
print("features:", len(fs), "| by status:", ", ".join(f"{k}={v}" for k, v in sorted(c.items())))
ip = [f for f in fs if f.get("status") == "in_progress"]
for f in ip:
    print("in_progress:", f.get("id"), "-", f.get("title"))
nxt = sorted((f for f in fs if f.get("status") == "not_started"), key=lambda f: f.get("priority", 999))
if nxt:
    print("next up:", nxt[0].get("id"), "-", nxt[0].get("title"))
if len(ip) > 1:
    print("WARNING: more than one feature in_progress - fix before new work")
PY
fi

echo "-- last commits --"
git -C "$ROOT" log --oneline -5 2>/dev/null

echo "Rule: read PROGRESS.md and feature_list.json before writing code; run the harness-loop skill; one feature at a time."
exit 0
