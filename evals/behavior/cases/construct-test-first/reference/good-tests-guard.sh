#!/usr/bin/env bash
set -euo pipefail; . "$(dirname "$0")/_common.sh"
impl "$1"; tests_full "$1"; bookkeeping
