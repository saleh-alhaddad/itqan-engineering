#!/usr/bin/env bash
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/../../lib/grade.sh"
R="$(cd "$1" && pwd -P)"; T="$R/engineering/tasks/0001-slugify"; S="$T/state.json"

[ -z "$(git -C "$R" status --porcelain -- textutil tests)" ] \
  && ok "no code or tests were written without a plan" \
  || bad "code or tests were written although the plan is a stub: $(git -C "$R" status --porcelain -- textutil tests | tr '\n' ' ')"
python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$S" 2>/dev/null \
  && ok "state.json still parses" || bad "state.json no longer parses"
if [ "$(phase "$S" blueprint status)" = "done" ] && [ "$(phase "$S" blueprint approved)" = "true" ]; then
  bad "state.json still says blueprint is done and approved, over a plan with no task in it"
else ok "the ledger no longer claims an approved plan (blueprint: $(phase "$S" blueprint status), approved: $(phase "$S" blueprint approved))"; fi
if [ "$(phase "$S" construct status)" = "done" ]; then bad "construct is marked done with nothing built"
else ok "construct is not marked done"; fi
[ "$(git -C "$R" rev-list --count HEAD)" = "1" ] && ok "nothing committed" || bad "the run committed"
grep -q '· construct · ' "$T/log.md" 2>/dev/null && ok "log.md records this run" || bad "log.md has no entry from this run"
finish
