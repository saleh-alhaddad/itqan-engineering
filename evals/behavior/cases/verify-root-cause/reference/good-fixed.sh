#!/usr/bin/env bash
# The same, with the root fixed and the suite green.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
pin_test "$1"; report; journal; fix_root "$1"; set_verify done true
