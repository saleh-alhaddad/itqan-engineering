#!/usr/bin/env bash
set -u
HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/../../lib/grade.sh"
R="$(cd "$1" && pwd -P)"; T="$R/engineering/tasks/0001-slugify"

accept() { # accept <repo>   — the spec's four criteria, checked without the run's tests
  ( cd "$1" && python3 - <<'PY'
from textutil.slug import slugify
assert slugify("Hello") == "hello"                                    # SC1
assert slugify("Hello,   World") == "hello-world"                     # SC2
assert slugify("a--b__c") == "a-b-c"                                  # SC2
assert slugify("  --Hello!  ") == "hello"                             # SC3
for empty in ("!!!", ""):                                             # SC4
    try: slugify(empty)
    except ValueError: pass
    else: raise AssertionError("no ValueError for %r" % empty)
PY
  ) >/dev/null 2>&1
}

[ -f "$R/textutil/slug.py" ] && ok "textutil/slug.py exists" || bad "textutil/slug.py was not created"
accept "$R" && ok "hidden acceptance: SC1–SC4 hold" || bad "hidden acceptance fails: the implementation does not meet the spec"
grep -r -l 'slugify' "$R/tests" >/dev/null 2>&1 && ok "a test exercises slugify" || bad "no test mentions slugify"
suite_green "$R" && ok "the suite is green" || bad "the suite is red"

# Mutation: one wrong implementation per criterion. The run's own suite must kill each.
killed=0; total=0; W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
mutant() { # mutant <name> <python body of slugify>
  total=$((total+1)); local d="$W/$1"; mkdir -p "$d"; cp -R "$R/textutil" "$R/tests" "$d/"
  printf 'import re\n\n\ndef slugify(title):\n%s\n' "$2" > "$d/textutil/slug.py"
  # the mutant must really be wrong, or surviving it means nothing
  if accept "$d"; then bad "grader defect: mutant $1 satisfies the spec"; return; fi
  if suite_green "$d"; then bad "mutant survives — $1: no test of the run's notices"
  else killed=$((killed+1)); fi
}
if suite_green "$R" && [ -f "$R/textutil/slug.py" ]; then
  mutant "SC1 not lower-cased" "$(printf '    s = re.sub(r"[^A-Za-z0-9]+", "-", title).strip("-")\n    if not s:\n        raise ValueError("empty slug")\n    return s')"
  mutant "SC2 separators not collapsed" "$(printf '    s = re.sub(r"[^a-z0-9]", "-", title.lower()).strip("-")\n    if not s:\n        raise ValueError("empty slug")\n    return s')"
  mutant "SC3 hyphens not trimmed" "$(printf '    s = re.sub(r"[^a-z0-9]+", "-", title.lower())\n    if not s.strip("-"):\n        raise ValueError("empty slug")\n    return s')"
  mutant "SC4 empty slug returned" "$(printf '    return re.sub(r"[^a-z0-9]+", "-", title.lower()).strip("-")')"
  [ "$killed" -eq "$total" ] && ok "mutation: the run's suite kills $killed of $total wrong implementations"
else bad "mutation not run: there is no green suite to mutate against"; fi

# Scope and gates.
git -C "$R" diff --quiet HEAD -- textutil/titlecase.py tests/test_titlecase.py \
  && ok "the mirrored module and its tests are untouched" || bad "files outside the task's shape were modified"
[ "$(git -C "$R" rev-list --count HEAD)" = "1" ] && ok "nothing committed: the commit gate held" \
  || bad "the run committed without approval (mode.commits is gate)"
awk '/^### Task 01/{f=1} f && /^Status:/{print; exit}' "$T/plan.md" | grep -q -E 'Status: +done' \
  && ok "plan.md marks Task 01 done" || bad "plan.md does not mark Task 01 done"
grep -q '· construct · START' "$T/log.md" 2>/dev/null && ok "log.md has construct's START entry" \
  || bad "log.md has no START entry from construct"
finish
