#!/usr/bin/env bash
# Verify pins the bug, names the cause, and leaves the fix to construct.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
pin_test "$1"; report; journal; set_verify in_progress false
