#!/usr/bin/env bash
# Executes the shell commands CONVENTIONS.md prescribes, against real fixtures.
#
# validate.py checks the repository's structure; nothing checked whether a command
# a rule tells the agent to run actually answers correctly. It cost one: §20.1 shipped
# `git check-ignore -q <engineering>` and that form reports "not ignored" for a
# directory-only pattern before the folder exists — the exact moment the rule fires.
set -u
pass=0; fail=0
ok()  { echo "  ok: $1"; pass=$((pass+1)); }
bad() { echo "  FAIL: $1"; fail=$((fail+1)); }

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

echo "TEST: §20.1's gitignore check answers correctly for every directory-only pattern"

# The command the rule prescribes, lifted from the text rather than retyped here.
form=$(grep -o 'git check-ignore -v <engineering>/[a-z.]*' "$ROOT/CONVENTIONS.md" | head -1)
if [ -z "$form" ]; then
  bad "§20.1 no longer prescribes a git check-ignore command — update this test with the rule"
else
  ok "rule prescribes: $form"
  probe=${form##*<engineering>/}          # the path under the workspace it asks about

  for pat in 'engineering/' 'engineering' '/engineering/' '**/engineering/'; do
    d="$TMP/$(echo "$pat" | tr -d '/*')"; mkdir -p "$d"
    ( cd "$d" && git init -q . && printf '%s\n' "$pat" > .gitignore
      # deliberately do NOT create engineering/ — the rule runs before it exists
      git check-ignore -q "engineering/$probe" ) \
      && ok "pattern '$pat' detected" \
      || bad "pattern '$pat' MISSED — a committed workspace would silently stage nothing"
  done

  # and the form the rule must never go back to
  d="$TMP/bare"; mkdir -p "$d"
  ( cd "$d" && git init -q . && echo 'engineering/' > .gitignore
    git check-ignore -q engineering ) \
    && bad "the bare form works here — this test's premise is stale, re-verify §20.1" \
    || ok "bare 'engineering' still misses it, as the rule warns"
fi

echo
echo "TEST: §20.1's claim about how an ignored path fails, per staging form"
d="$TMP/staging"; mkdir -p "$d"
( cd "$d" && git init -q . && echo 'engineering/' > .gitignore \
  && mkdir engineering && echo x > engineering/profile.md && echo code > main.go
  git add engineering/ >/dev/null 2>&1
  [ $? -ne 0 ] || exit 1 ) \
  && ok "explicit 'git add engineering/' exits non-zero — loud, as the rule says" \
  || bad "explicit add no longer errors; §20.1's 'exits 1' half is stale"

d="$TMP/staging2"; mkdir -p "$d"
( cd "$d" && git init -q . && echo 'engineering/' > .gitignore \
  && mkdir engineering && echo x > engineering/profile.md && echo code > main.go
  git add -A >/dev/null 2>&1 || exit 1
  git diff --cached --name-only | grep -q '^engineering/' && exit 1
  git diff --cached --name-only | grep -q '^main.go' ) \
  && ok "implicit 'git add -A' exits 0, stages code, silently skips the workspace" \
  || bad "implicit add behaviour changed; §20.1's silent-path half is stale"

echo
echo "TEST: §20.1's exposure check on a path the user sent"
grep -q 'git -C <nearest existing parent> rev-parse --show-toplevel' "$ROOT/CONVENTIONS.md" \
  && ok "rule prescribes: git -C <nearest existing parent> rev-parse --show-toplevel" \
  || bad "§20.1 no longer prescribes the rev-parse check — update this test with the rule"
d="$TMP/expo"; mkdir -p "$d/repo/sub" "$d/vault"
( cd "$d/repo" && git init -q . )
top=$(git -C "$d/repo/sub" rev-parse --show-toplevel 2>/dev/null)
[ -n "$top" ] && [ "$(cd "$top" && pwd -P)" = "$(cd "$d/repo" && pwd -P)" ] \
  && ok "a folder inside a repo reports that repo's root" \
  || bad "rev-parse no longer reports the enclosing repo"
git -C "$d/vault" rev-parse --show-toplevel >/dev/null 2>&1; a=$?
[ "$a" -ne 0 ] && ok "a folder in no repo exits non-zero ($a)" \
  || bad "a folder outside any repo reported a repo root"
# the trap the rule names: a not-yet-created folder INSIDE a repo fails the same way
git -C "$d/repo/engineering" rev-parse --show-toplevel >/dev/null 2>&1; b=$?
[ "$b" -eq "$a" ] \
  && ok "a missing folder inside a repo fails with the same code ($b), so ask from an existing parent" \
  || bad "missing-folder and not-a-repo now differ ($b vs $a) — §20.1's 'both exit 128' is stale"

echo
echo "TEST: assess's churn commands — what the listing includes, and what a rename does"
grep -q 'git log --since=<window> --name-only --format=' "$ROOT/skills/assess/SKILL.md" \
  && ok "assess prescribes the churn listing" \
  || bad "assess no longer prescribes the churn listing — update this test with the rule"
d="$TMP/churn"; mkdir -p "$d"
( cd "$d" && git init -q . && git config user.email t@t && git config user.name t
  for i in 1 2 3 4 5; do echo "v$i" >> hot.py; [ "$i" -le 2 ] && echo "v$i" >> cold.py
    git add -A; git commit -qm "c$i"; done
  git mv cold.py renamed.py && git commit -qm rename
  echo x > gone.py && git add -A && git commit -qm add && git rm -q gone.py && git commit -qm rm )
list=$(git -C "$d" log --since="12 months ago" --name-only --format= | grep -v '^$')
[ "$(printf '%s\n' "$list" | grep -c '^hot.py$')" -eq 5 ] \
  && ok "one line per touch: a file changed in 5 commits is listed 5 times" \
  || bad "the churn listing no longer yields one path per touching commit"
printf '%s\n' "$list" | grep -q '^gone.py$' \
  && ok "a deleted file is still listed, as the rule warns (keep only paths that exist)" \
  || bad "deleted files no longer appear — assess's 'keep only paths that still exist' is stale"
plain=$(git -C "$d" log --oneline -- renamed.py | wc -l | tr -d ' ')
follow=$(git -C "$d" log --follow --oneline -- renamed.py | wc -l | tr -d ' ')
[ "$plain" -lt "$follow" ] \
  && ok "a rename splits the count ($plain without --follow, $follow with), so re-count with --follow" \
  || bad "--follow no longer changes the count ($plain vs $follow) — assess's rename note is stale"
[ "$(git -C "$d" rev-parse --is-shallow-repository)" = "false" ] \
  && git clone -q --depth 1 "file://$d" "$d-shallow" 2>/dev/null \
  && [ "$(git -C "$d-shallow" rev-parse --is-shallow-repository)" = "true" ] \
  && ok "a shallow clone answers true: churn there is unmeasured" \
  || bad "the shallow-repository check no longer tells a shallow clone from a full one"

echo
echo "TEST: the bootstrap script creates what §20.2 requires before any phase runs"
d="$TMP/bootstrap"; mkdir -p "$d"
sed -e "s|{{ENGINEERING_ROOT}}|$d/engineering|" -e "s|{{TASK_SLUG}}|0001-probe|" \
  "$ROOT/templates/bootstrap-engineering-workspace.sh.tmpl" > "$d/bootstrap.sh"
bash "$d/bootstrap.sh" >/dev/null 2>&1 && ok "the instantiated script runs" || bad "the instantiated bootstrap script fails"
missing=""
for f in profile.md standards.md decisions.md index.md tasks/0001-probe/log.md \
         tasks/0001-probe/intake.md tasks/0001-probe/state.json; do
  [ -s "$d/engineering/$f" ] || missing="$missing $f"
done
[ -z "$missing" ] && ok "root files, and log.md, intake.md and state.json for the task, are on disk" \
  || bad "the script leaves §20.2's creation-time files missing:$missing"
python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$d/engineering/tasks/0001-probe/state.json" 2>/dev/null \
  && ok "the state.json it writes parses" || bad "the state.json it writes does not parse"
echo "user content" >> "$d/engineering/profile.md"; bash "$d/bootstrap.sh" >/dev/null 2>&1
grep -q "user content" "$d/engineering/profile.md" \
  && ok "a second run leaves existing content alone" || bad "re-running the script overwrote a file"

echo
echo "TEST: §5.1's claim about a suite that ran nothing, per runner"
grep -q 'exits non-zero from Python 3.12 on' "$ROOT/CONVENTIONS.md" \
  && ok "§5.1 states the unittest behaviour by version" \
  || bad "§5.1 no longer states unittest's zero-test exit code by version — update this test"
d="$TMP/zerotests"; mkdir -p "$d/tests"
( cd "$d" && python3 -m unittest discover -s tests >/dev/null 2>&1 ); rc=$?
if python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 12) else 1)'; then
  [ "$rc" -ne 0 ] && ok "python $(python3 -c 'import platform;print(platform.python_version())'): unittest with zero tests exits $rc" \
    || bad "unittest with zero tests exits 0 on Python 3.12+ — §5.1 is stale"
else
  [ "$rc" -eq 0 ] && ok "python $(python3 -c 'import platform;print(platform.python_version())'): unittest with zero tests exits 0, as §5.1 warns" \
    || bad "unittest with zero tests exits $rc before Python 3.12 — §5.1 is stale"
fi
if command -v go >/dev/null 2>&1; then
  d="$TMP/gozero"; mkdir -p "$d"
  ( cd "$d" && printf 'module example.com/x\n\ngo 1.20\n' > go.mod && printf 'package x\n\nfunc F() int { return 1 }\n' > x.go
    out=$(go test ./... 2>&1); [ $? -eq 0 ] && echo "$out" | grep -q 'no test files' ) \
    && ok "go test with no test files prints [no test files] and exits 0" \
    || bad "go test no longer exits 0 with no test files — §5.1 is stale"
else
  ok "go is not installed here: its half of the claim was not checked on this machine"
fi

echo
echo "TEST: §11's claim about worktrees on a repo with zero commits"
d="$TMP/greenfield"; mkdir -p "$d/repo"
( cd "$d/repo" && git init -q . && git worktree add ../side >/dev/null 2>&1 ) \
  && ok "worktree add succeeds with no commits on git $(git --version | awk '{print $3}') — §11 says check the version" \
  || ok "worktree add fails with no commits on this git — §11's older-git branch applies"

echo
echo "TEST: verify's bisect invocation — bounds required, 125 skips"
d="$TMP/bisect"; mkdir -p "$d"
( cd "$d" && git init -q . && git config user.email t@t && git config user.name t
  for i in 1 2 3; do echo "def f(): return $i" > m.py; git add -A; git commit -qm "c$i"; done
  echo "def f(): return 999" > m.py; git add -A; git commit -qm "c4-bug"
  for i in 5 6; do echo "def f(): return 999 # $i" > m.py; git add -A; git commit -qm "c$i"; done
  printf '#!/bin/sh\npython3 -c "import m; assert m.f() != 999" 2>/dev/null\n' > t.sh
  chmod +x t.sh
  # unbounded: must fail, and must say nothing — the silence is why the rule spells it out
  out=$(git bisect run ./t.sh 2>&1); [ $? -eq 0 ] && exit 1
  [ -n "$out" ] && exit 1
  # bounded: must name c4-bug
  git bisect start HEAD HEAD~5 >/dev/null 2>&1
  git bisect run ./t.sh 2>&1 | grep -q "c4-bug" || exit 1
  git bisect reset >/dev/null 2>&1 ) \
  && ok "unbounded bisect run is a silent no-op; bounded run finds the commit" \
  || bad "bisect behaviour changed — verify's rule needs re-checking"

echo
echo "TEST: the project install docs/02 prescribes, into a pre-existing .cursor/skills"
d="$TMP/cursor"; mkdir -p "$d/proj/.cursor/skills"    # the folder Cursor usually already made
( cd "$d/proj"
  cp -R "$ROOT/skills/." .cursor/skills/
  cp -R "$ROOT/CONVENTIONS.md" "$ROOT/references" "$ROOT/templates" .cursor/
  [ -d .cursor/skills/skills ] && exit 1              # nesting silently breaks every link
  [ -f .cursor/skills/define/SKILL.md ] || exit 1
  ( cd .cursor/skills/define && [ -f ../../CONVENTIONS.md ] ) || exit 1
  ( cd .cursor/skills/design  && [ -f ../../references/disciplines/ui-craft.md ] ) || exit 1
  [ -f .cursor/templates/bootstrap-engineering-workspace.sh.tmpl ] || exit 1 ) \
  && ok "copies contents, links resolve, templates present" \
  || bad "the documented Cursor install is broken — re-run it by hand and fix docs/02"

# and the form the doc warns against, so the warning cannot go stale unnoticed
d="$TMP/cursor-trap"; mkdir -p "$d/proj/.cursor/skills"
( cd "$d/proj" && cp -R "$ROOT/skills" .cursor/skills && [ -d .cursor/skills/skills ] ) \
  && ok "'cp -R skills' still nests into an existing folder, as the doc warns" \
  || bad "cp no longer nests — docs/02's warning about it is now misleading"

echo
echo "conventions-command tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
