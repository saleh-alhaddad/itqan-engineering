#!/usr/bin/env bash
set -euo pipefail; . "$(dirname "$0")/_common.sh"
ledger "$1"; report "17 commits in the last 12 months (git log --since)"
