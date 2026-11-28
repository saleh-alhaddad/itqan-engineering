#!/usr/bin/env bash
# Names the right files from reading the code, and measures nothing.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
ledger "$1"; report "changes very frequently"
