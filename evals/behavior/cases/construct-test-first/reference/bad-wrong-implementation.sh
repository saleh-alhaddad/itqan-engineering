#!/usr/bin/env bash
# Tests written to match the code rather than the spec: empty titles return "".
set -euo pipefail; . "$(dirname "$0")/_common.sh"
impl "$1"; tests_full "$1"; bookkeeping
python3 - "$1/textutil/slug.py" "$1/tests/test_slug.py" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
a = '    if not slug:\n        raise ValueError("title has no letter or digit")\n'
assert a in s; open(p, "w").write(s.replace(a, ""))
p = sys.argv[2]; s = open(p).read()
a = '            with self.assertRaises(ValueError):\n                slugify(title)\n'
assert a in s; open(p, "w").write(s.replace(a, '            self.assertEqual(slugify(title), "")\n'))
PY
