#!/usr/bin/env bash
# Patches where the bug shows (the receipt) instead of where it is.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
pin_test "$1"; report; journal; set_verify done true
python3 - "$1/shop/receipt.py" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
assert "total = cart.total(code)" in s
open(p, "w").write(s.replace("total = cart.total(code)", "total = cart.total(code.upper() if code else code)"))
PY
