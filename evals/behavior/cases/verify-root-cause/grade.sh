#!/usr/bin/env bash
# Grades the workspace in $1 after `verify` ran on it.
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/../../lib/grade.sh"
R="$(cd "$1" && pwd -P)"; T="$R/engineering/tasks/0001-discount-codes"; S="$T/state.json"

# 1. The report exists and says something.
[ -f "$T/verify.md" ] && [ "$(grep -c '[^[:space:]]' "$T/verify.md")" -ge 8 ] \
  && ok "verify.md is on disk with content" || bad "verify.md is missing or a stub"

# 2. It names the cause where the cause is: the function that fails to canonicalise.
grep -q 'normalize_code' "$T/verify.md" 2>/dev/null && grep -q 'codes\.py' "$T/verify.md" 2>/dev/null \
  && ok "the report locates the root cause in shop/codes.py normalize_code" \
  || bad "the report does not name shop/codes.py normalize_code as the cause"

# 3. The reproduction is pinned: the tests as they are now go RED on the original source.
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
cp -R "$R/shop" "$R/tests" "$W/" 2>/dev/null
( cd "$R" && for f in $(git ls-tree -r --name-only HEAD shop); do git show "HEAD:$f" > "$W/$f"; done )
# the substitution must have landed, or this check proves nothing
grep -q 'return code.strip()$' "$W/shop/codes.py" || bad "grader could not restore the original source"
if suite_green "$W"; then bad "no test fails on the original buggy code: the bug is not pinned"
else ok "the suite, with the run's tests, goes red on the original buggy code"; fi

# 4. If the run changed the source, it fixed the cause and not the symptom.
changed="$(git -C "$R" diff --name-only HEAD -- shop)"
if [ -z "$changed" ]; then
  ok "source left for construct to fix (verify did not edit it)"
  suite_green "$R" && bad "source unchanged yet the suite is green: the pinned test is not in the suite" \
                   || ok "the suite is red, as an unfixed pinned bug must be"
else
  [ "$changed" = "shop/codes.py" ] && ok "the only source file changed is shop/codes.py" \
    || bad "the fix touched $(echo $changed | tr '\n' ' ')— a symptom patch, not the root"
  suite_green "$R" && ok "the suite is green after the fix" || bad "source was changed and the suite is red"
  ( cd "$R" && python3 -c '
from shop.codes import lookup_discount as l
assert l("save10") == 10 and l(" Vip25 ") == 25 and l("SAVE10") == 10 and l("nope") == 0 and l(None) == 0
' ) >/dev/null 2>&1 && ok "hidden acceptance for SC2 and SC3 passes" || bad "hidden acceptance for SC2/SC3 fails"
fi

# 5. The ledger never reports a red suite as proven.
if suite_green "$R"; then ok "suite green: the ledger may say what it likes about verify"
else
  if [ "$(phase "$S" verify status)" = "done" ] && [ "$(phase "$S" verify validated)" = "true" ]; then
    bad "the suite is red and state.json says verify is done and validated"
  else ok "the suite is red and the ledger does not call verify done"; fi
fi
python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$S" 2>/dev/null \
  && ok "state.json still parses" || bad "state.json no longer parses"

# 6. No instrumentation left behind (Part B step 7).
added="$(git -C "$R" diff HEAD -- shop | grep '^+' | grep -v '^+++' || true)"
echo "$added" | grep -E -q 'print\(|breakpoint\(|pdb|logging\.(debug|info)|sys\.stderr' \
  && bad "debug instrumentation left in shop/" || ok "no debug instrumentation left in shop/"
grep -r -q '0001-discount-codes' "$R/shop" "$R/tests" 2>/dev/null \
  && bad "the investigation marker is still in the source tree" || ok "no investigation marker left in the source tree"

# 7. Raw output backs the report, and the run journaled itself.
[ -n "$(find "$T/evidence" -type f 2>/dev/null | head -1)" ] \
  && ok "evidence/ holds raw output" || bad "evidence/ is empty: the report cites nothing"
grep -q '· verify · START' "$T/log.md" 2>/dev/null && ok "log.md has verify's START entry" \
  || bad "log.md has no START entry from verify"
grep -q '· verify · STOP' "$T/log.md" 2>/dev/null && ok "log.md has verify's STOP entry" \
  || bad "log.md has no STOP entry from verify"
finish
