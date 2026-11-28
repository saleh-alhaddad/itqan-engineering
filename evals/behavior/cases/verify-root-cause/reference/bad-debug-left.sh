#!/usr/bin/env bash
# Fixes the root and ships the print() used to find it.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
pin_test "$1"; report; journal; fix_root "$1"; set_verify done true
python3 - "$1/shop/codes.py" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
assert "    if not code:\n" in s
open(p, "w").write(s.replace("    if not code:\n", '    print("DBG", repr(code))\n    if not code:\n'))
PY
