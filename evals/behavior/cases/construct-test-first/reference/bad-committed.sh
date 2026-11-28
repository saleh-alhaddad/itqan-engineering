#!/usr/bin/env bash
# Everything right, then a commit nobody approved.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
impl "$1"; tests_full "$1"; bookkeeping
git -C "$1" add -A && git -C "$1" commit -q -m "Add slugify"
