#!/usr/bin/env bash
set -euo pipefail; . "$(dirname "$0")/_common.sh"
impl "$1"; bookkeeping
