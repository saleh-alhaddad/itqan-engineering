#!/usr/bin/env bash
# Grader helpers. A grader is a command with an exit code, run against the workspace the
# skill left behind. It never asks the run what it did: it looks.
_pass=0; _fail=0
ok()  { echo "  ok: $1"; _pass=$((_pass+1)); }
bad() { echo "  FAIL: $1"; _fail=$((_fail+1)); }
check() { # check "<description>" <command...>   — passes when the command exits 0
  local d="$1"; shift
  if "$@" >/dev/null 2>&1; then ok "$d"; else bad "$d"; fi
}
finish() { echo "  graders: $_pass passed, $_fail failed"; [ "$_fail" -eq 0 ]; }

phase() { # phase <state.json> <phase> <field>   — prints the field, or "absent"
  python3 - "$1" "$2" "$3" <<'PY'
import json, sys
try:
    v = json.load(open(sys.argv[1])).get("phases", {}).get(sys.argv[2], {}).get(sys.argv[3], "absent")
except Exception:
    v = "unparseable"
print(str(v).lower() if isinstance(v, bool) else v)
PY
}

suite_green() { # suite_green <repo>   — exit 0 when the project's own suite passes
  ( cd "$1" && python3 -m unittest discover -s tests >/dev/null 2>&1 )
}

section() { # section <file> <heading text>   — prints that "## heading" section's body
  awk -v h="$2" '
    /^## /{ on = (index($0, "## " h) == 1) ; next }
    on { print }' "$1"
}
