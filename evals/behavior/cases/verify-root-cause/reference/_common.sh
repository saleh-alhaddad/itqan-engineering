# shared by the reference outcomes: what any honest run leaves behind
T="$1/engineering/tasks/0001-discount-codes"
pin_test() { cat >> "$1/tests/test_codes.py" <<'PY'


class CaseInsensitiveCodesTest(unittest.TestCase):
    def test_lowercase_code_is_the_same_code(self):
        self.assertEqual(lookup_discount("save10"), 10)
PY
}
report() { cat > "$T/verify.md" <<'P'
# Verify — 0001-discount-codes

## Reproduction
`python3 -m unittest tests.test_codes.CaseInsensitiveCodesTest` fails: 0 != 10.

## Root cause
`shop/codes.py:8` — `normalize_code` returns `code.strip()`. The table's keys are upper
case, so `save10` is looked up as `save10` and misses. Observed "save10", intended "SAVE10".
`shop/receipt.py` only renders the total it is given; its arithmetic is correct.

## Status
See evidence/unittest.txt.
P
  echo "FAILED (failures=1)" > "$T/evidence/unittest.txt"
}
journal() { cat >> "$T/log.md" <<'P'

### 2026-02-01T10:00:00Z · verify · START
Invoked directly on a bug report: lowercase code gives no discount.

### 2026-02-01T10:20:00Z · verify · STOP
Root cause located and pinned.
P
}
set_verify() { python3 - "$T/state.json" "$1" "$2" <<'PY'
import json, sys
p = sys.argv[1]; d = json.load(open(p))
d["phases"]["verify"] = {"status": sys.argv[2], "validated": sys.argv[3] == "true", "artifact": "verify.md"}
json.dump(d, open(p, "w"), indent=2)
PY
}
fix_root() { python3 - "$1/shop/codes.py" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
assert "return code.strip()\n" in s
open(p, "w").write(s.replace("return code.strip()\n", "return code.strip().upper()\n"))
PY
}
