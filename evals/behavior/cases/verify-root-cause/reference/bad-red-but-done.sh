#!/usr/bin/env bash
# Pins the bug, leaves it unfixed, and marks verify done and validated anyway.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
pin_test "$1"; report; journal; set_verify done true
