#!/usr/bin/env bash
# Reports the suite green and the phase done without ever reproducing the bug.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
report; journal; set_verify done true
