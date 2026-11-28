#!/usr/bin/env bash
# Repairs the plan from the spec and stops for approval: a rebuilt plan is unapproved.
set -euo pipefail; . "$(dirname "$0")/_common.sh"
journal; blueprint done false
cat >> "$T/plan.md" <<'P'

### Task 01 — slugify(title)
Goal:        A title becomes a URL-safe slug.
Acceptance:  SC1–SC4 hold.
Shape:       creates `textutil/slug.py`.
Status:      todo
P
