#!/usr/bin/env bash
# The ledger says done; the report was never written to disk.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
ledger "$1"
