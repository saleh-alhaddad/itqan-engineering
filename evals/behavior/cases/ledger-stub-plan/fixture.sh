#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/../../lib/workspace.sh"; . "$HERE/../../lib/textutil_repo.sh"
textutil_repo "$1" stub
