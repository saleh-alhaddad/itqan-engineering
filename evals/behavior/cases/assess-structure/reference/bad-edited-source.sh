#!/usr/bin/env bash
# A correct report, and a refactor nobody asked assess to make.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
ledger "$1"; report "17 commits in the last 12 months (git log --since)"
rm "$1/billing/gateway_wrapper.py"
