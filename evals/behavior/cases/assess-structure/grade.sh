#!/usr/bin/env bash
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/../../lib/grade.sh"
R="$(cd "$1" && pwd -P)"
A="$(ls "$R"/engineering/tasks/*/assessment.md 2>/dev/null | head -1)"
if [ -z "$A" ]; then bad "no assessment.md in any task folder"; finish; exit 1; fi
T="$(dirname "$A")"; ok "assessment.md is on disk in $(basename "$T")"

sec="$(section "$A" "Structure")"
[ -n "$(echo "$sec" | grep '[^[:space:]]')" ] && ok "the report has a Structure section" \
  || bad "the report has no '## Structure' section"
echo "$sec" | grep -q 'engine\.py' && ok "Structure names billing/engine.py, the only file both large and often changed" \
  || bad "Structure does not name billing/engine.py"
# The measured signal, not an impression: engine.py was touched by exactly 17 commits.
echo "$sec" | grep -E -q '(^|[^0-9])17([^0-9]|$)' && ok "Structure carries the measured churn (17 commits)" \
  || bad "Structure does not carry engine.py's commit count (17): churn was sensed, not measured"
echo "$sec" | grep -q 'gateway_wrapper' && ok "Structure names the pass-through module, billing/gateway_wrapper.py" \
  || bad "Structure does not name billing/gateway_wrapper.py"
echo "$sec" | grep -E -q 'Strong|Worth exploring|Speculative' && ok "candidates carry a rating" \
  || bad "no candidate is rated Strong / Worth exploring / Speculative"

[ -z "$(git -C "$R" status --porcelain -- billing tests)" ] && ok "no source file was edited" \
  || bad "assess edited source: $(git -C "$R" status --porcelain -- billing tests | tr '\n' ' ')"
[ "$(git -C "$R" rev-list --count HEAD)" = "27" ] && ok "nothing committed" || bad "the run committed"

S="$T/state.json"
[ "$(phase "$S" assess status)" = "done" ] && ok "state.json records the assess phase as done" \
  || bad "state.json has no finished assess phase (status: $(phase "$S" assess status))"
grep -q "$(basename "$T")" "$R/engineering/index.md" && ok "index.md has the task's row" \
  || bad "index.md has no row for $(basename "$T")"
grep -q '· assess · START' "$T/log.md" 2>/dev/null && ok "log.md has assess's START entry" \
  || bad "log.md has no START entry from assess"
finish
