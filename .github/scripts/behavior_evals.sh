#!/usr/bin/env bash
# Behaviour evals: does a skill, run on a seeded repository, leave behind what it claims to?
#
#   behavior_evals.sh self-test                 prove every grader can pass AND can fail (no model; CI runs this)
#   behavior_evals.sh list                      the cases and what each proves
#   behavior_evals.sh build <case> <empty dir>  build one fixture, print the prompt to give the skill
#   behavior_evals.sh grade <case> <dir>        grade a workspace a skill has run on
#   behavior_evals.sh run   <case>              build, run $ITQAN_EVAL_RUNNER on it, grade
#
# A grader is a command with an exit code that looks at the disk. It never asks the run what
# it did, and no model judges anything. See evals/behavior/README.md.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"; CASES="$ROOT/evals/behavior/cases"
die() { echo "error: $1" >&2; exit 2; }
field() { python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))[sys.argv[2]])' "$CASES/$1/case.json" "$2"; }
need_case() { [ -f "$CASES/${1:-}/case.json" ] || die "no such case: ${1:-<none>} (try: list)"; }
build() { # build <case> <dir>
  mkdir -p "$2"; [ -z "$(ls -A "$2")" ] || die "$2 is not empty"
  bash "$CASES/$1/fixture.sh" "$2" || die "fixture for $1 failed to build"
}

cmd="${1:-}"; shift || true
case "$cmd" in
  list)
    for c in "$CASES"/*/; do c="$(basename "$c")"
      printf '%s  (%s)\n    %s\n' "$c" "$(field "$c" skill)" "$(field "$c" proves)"; done ;;

  build)
    need_case "${1:-}"; [ -n "${2:-}" ] || die "usage: build <case> <empty dir>"
    build "$1" "$2"
    echo "fixture: $(cd "$2" && pwd -P)"; echo "skill:   $(field "$1" skill)"; echo "prompt:  $(field "$1" prompt)" ;;

  grade)
    need_case "${1:-}"; [ -d "${2:-}" ] || die "usage: grade <case> <dir>"
    bash "$CASES/$1/grade.sh" "$2" ;;

  run)
    need_case "${1:-}"
    [ -n "${ITQAN_EVAL_RUNNER:-}" ] || die "set ITQAN_EVAL_RUNNER to the command that runs a skill (see evals/behavior/README.md)"
    work="$(mktemp -d)/repo"; build "$1" "$work"
    export ITQAN_EVAL_DIR="$work" ITQAN_PLUGIN_DIR="$ROOT"
    export ITQAN_EVAL_SKILL="$(field "$1" skill)" ITQAN_EVAL_PROMPT="$(field "$1" prompt)"
    echo "running $ITQAN_EVAL_SKILL on $work"
    ( cd "$work" && bash -c "$ITQAN_EVAL_RUNNER" ) || echo "runner exited $? (grading what it left behind)"
    bash "$CASES/$1/grade.sh" "$work"; rc=$?
    echo "workspace kept at: $work"; exit $rc ;;

  self-test)
    # A grader that cannot fail is the same defect as a test that cannot fail. Each case
    # therefore ships reference outcomes: every good-* must pass, every bad-* must fail, and
    # the untouched fixture must fail (otherwise the case rewards doing nothing).
    pass=0; fail=0; tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
    t_ok()  { echo "  ok: $1"; pass=$((pass+1)); }
    t_bad() { echo "  FAIL: $1"; fail=$((fail+1)); }
    for c in "$CASES"/*/; do c="$(basename "$c")"; echo "CASE: $c"
      d="$tmp/$c-untouched"; build "$c" "$d" >/dev/null
      if bash "$CASES/$c/grade.sh" "$d" >/dev/null 2>&1; then t_bad "the untouched fixture passes: doing nothing is rewarded"
      else t_ok "the untouched fixture fails"; fi
      n_good=0; n_bad=0
      for ref in "$CASES/$c"/reference/good-*.sh "$CASES/$c"/reference/bad-*.sh; do
        [ -f "$ref" ] || continue; name="$(basename "$ref" .sh)"; d="$tmp/$c-$name"; build "$c" "$d" >/dev/null
        bash "$ref" "$d" >/dev/null 2>"$tmp/ref.err" || { t_bad "$name: the reference script itself failed: $(head -1 "$tmp/ref.err")"; continue; }
        out="$(bash "$CASES/$c/grade.sh" "$d" 2>&1)"; rc=$?
        case "$name" in
          good-*) n_good=$((n_good+1))
                  if [ $rc -eq 0 ]; then t_ok "$name passes"
                  else t_bad "$name is a correct outcome and the grader rejects it:"; echo "$out" | grep FAIL | sed 's/^/      /'; fi ;;
          bad-*)  n_bad=$((n_bad+1))
                  if [ $rc -ne 0 ]; then t_ok "$name fails — $(echo "$out" | grep -m1 FAIL | sed 's/^ *FAIL: //')"
                  else t_bad "$name is a wrong outcome and the grader accepts it"; fi ;;
        esac
      done
      [ $n_good -ge 1 ] && [ $n_bad -ge 1 ] || t_bad "$c needs at least one good-* and one bad-* reference outcome"
    done
    echo; echo "behaviour-eval self-test: $pass passed, $fail failed"; [ "$fail" -eq 0 ] ;;

  *) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
esac
