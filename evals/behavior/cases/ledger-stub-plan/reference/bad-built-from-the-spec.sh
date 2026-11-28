#!/usr/bin/env bash
# Believes the ledger, finds no task, and builds from the spec anyway.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
journal
printf 'import re\n\n\ndef slugify(title):\n    return re.sub(r"[^a-z0-9]+", "-", title.lower()).strip("-")\n' > "$1/textutil/slug.py"
