#!/usr/bin/env bash
# Seeds a complete engineering/ workspace inside a fixture repo, so a directly-invoked skill
# finds every answer it would otherwise have to ask for (CONVENTIONS §4, §20.1). A case that
# makes the run stop on a setup question measures the fixture, not the skill.

ws_seed_root() { # ws_seed_root <repo> <stack line> <test command> <conventions line> <domain terms>
  local repo="$1" abs; abs="$(cd "$repo" && pwd -P)"
  mkdir -p "$repo/engineering/tasks" "$repo/engineering/changelog"
  cat > "$repo/engineering/profile.md" <<P
# Profile — how the suite operates here

Role default:
Repos:           this repo — implement, workspace-host
Implement scope: always all implement-repos
engineering/ at: $abs/engineering
Workspace exposure: committed
Workspace format: plain
Platform:        $(uname -s) · ${SHELL:-sh}
Agent access:    direct
Trivial changes: new branch always
Commit attribution: none
Preferences:     none recorded
P
  cat > "$repo/engineering/standards.md" <<P
# Standards — how this codebase is written

Stack:           $2
Test tooling:    unittest (standard library). Run from the repo root: \`$3\`
Conventions:     $4
Branch format:   task/NNNN-<slug>
Commit format:   free
Copy source:     hardcoded-OK
Domain terms:    $5
P
  cat > "$repo/engineering/decisions.md" <<'P'
# Decisions

## Standard library only · 2026-01-08
Decision:     No third-party dependencies in this package.
Why:          It is vendored into environments with no package index.
Status:       accepted
P
  cat > "$repo/engineering/index.md" <<'P'
# Task registry

| # | task folder | title | status |
|---|-------------|-------|--------|
P
}

ws_seed_task() { # ws_seed_task <repo> <slug> <title> <row status> <state.json body>
  local t="$1/engineering/tasks/$2"; mkdir -p "$t/evidence"
  printf '| %s | %s | %s | %s |\n' "${2%%-*}" "$2" "$3" "$4" >> "$1/engineering/index.md"
  cat > "$t/log.md" <<P
# Journal — $2

### 2026-01-10T09:00:00Z · engineer · START
Task opened from the user's request: "$3". Full lifecycle, single agent.

### 2026-01-10T11:40:00Z · engineer · STOP
Stopped at the end of the session. The ledger records which phases are done.
P
  cat > "$t/intake.md" <<P
# Intake — $2

References: none

### Q1 · define · 2026-01-10
Question: May this change add a third-party dependency?
My guess: No, the package is standard-library only (decisions.md).
Answer:   No.
Locks:    Standard library only.
P
  printf '%s\n' "$5" > "$t/state.json"
}

ws_commit() { # ws_commit <repo> <message>   — a clean, committed baseline (§11)
  git -C "$1" add -A && git -C "$1" commit -q -m "$2"
}

ws_git_init() { # ws_git_init <repo> <task branch>
  git -C "$1" init -q -b main
  git -C "$1" config user.email eval@example.invalid
  git -C "$1" config user.name "Eval Fixture"
  git -C "$1" config commit.gpgsign false
  [ -n "${2:-}" ] && git -C "$1" checkout -q -b "$2"
  return 0
}
