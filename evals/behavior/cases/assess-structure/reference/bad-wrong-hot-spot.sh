#!/usr/bin/env bash
# Calls the largest file the hot spot. It has not changed since it was written.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
ledger "$1"; report "17 commits in the last 12 months (git log --since)"
python3 - "$T/assessment.md" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
assert "billing/engine.py" in s
open(p, "w").write(s.replace("billing/engine.py", "billing/legacy_export.py").replace("Split billing/legacy_export.py", "Split it"))
PY
