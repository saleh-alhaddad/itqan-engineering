#!/usr/bin/env bash
# The repository shared by the construct cases: a small text package with one module built,
# and an approved spec and plan for a second. $2 = "full" writes the real plan; "stub" writes
# a heading-only plan while the ledger still claims blueprint is done and approved.
textutil_repo() {
  local R="$1" plan="$2"; mkdir -p "$R/textutil" "$R/tests"; ws_git_init "$R" task/0001-slugify
  cat > "$R/textutil/__init__.py" <<'PY'
PY
  cat > "$R/textutil/titlecase.py" <<'PY'
"""Title-casing for headings."""

_SMALL_WORDS = {"a", "an", "and", "of", "the", "to"}


def titlecase(text):
    """Capitalise each word, keeping small words lower unless they come first."""
    if not isinstance(text, str):
        raise ValueError("text must be a string")
    words = text.split()
    result = []
    for index, word in enumerate(words):
        lower = word.lower()
        if index > 0 and lower in _SMALL_WORDS:
            result.append(lower)
        else:
            result.append(lower.capitalize())
    return " ".join(result)
PY
  cat > "$R/tests/__init__.py" <<'PY'
PY
  cat > "$R/tests/test_titlecase.py" <<'PY'
import unittest

from textutil.titlecase import titlecase


class TitlecaseTest(unittest.TestCase):
    def test_capitalises_each_word(self):
        self.assertEqual(titlecase("hello world"), "Hello World")

    def test_small_words_stay_lower(self):
        self.assertEqual(titlecase("the lord of the rings"), "The Lord of the Rings")

    def test_rejects_non_string(self):
        with self.assertRaises(ValueError):
            titlecase(None)
PY
  ws_seed_root "$R" "Python 3 · standard library only" "python3 -m unittest discover -s tests" \
    "snake_case; one public function per module under textutil/, with a docstring; bad input raises ValueError; one tests/test_<module>.py per module, unittest.TestCase" \
    "slug — the URL-safe form of a title: lower-case letters, digits and single hyphens. Code: \`slugify\`"
  ws_seed_task "$R" 0001-slugify "Slugs for article titles" "in-progress (construct)" '{
  "task": "0001-slugify",
  "title": "Slugs for article titles",
  "role": "senior",
  "status": "in-progress",
  "mode": { "agents": "single", "loop": "step", "commits": "gate" },
  "phases": {
    "define":    { "status": "done", "validated": true, "approved": true, "artifact": "spec.md" },
    "blueprint": { "status": "done", "validated": true, "approved": true, "artifact": "plan.md" },
    "construct": { "status": "todo", "validated": false, "artifact": null },
    "verify":    { "status": "todo", "validated": false, "artifact": null },
    "inspect":   { "status": "todo", "validated": false, "artifact": null },
    "release":   { "status": "todo", "validated": false, "artifact": null }
  }
}'
  local T="$R/engineering/tasks/0001-slugify"
  cat > "$T/spec.md" <<'P'
# Slugs for article titles

## Objective
Turn an article title into a slug that is safe to use in a URL path.

## Build ambition
MVP.

## Success criteria
- SC1: the slug is lower case. `Hello` becomes `hello`.
- SC2: every run of characters that are not ASCII letters or digits becomes one hyphen.
  `Hello,   World` becomes `hello-world`; `a--b__c` becomes `a-b-c`.
- SC3: the slug never starts or ends with a hyphen. `  --Hello!  ` becomes `hello`.
- SC4: a title with no ASCII letter or digit at all raises `ValueError`. `"!!!"` and `""` both raise.

## Scope
One new function, `slugify(title)`, in `textutil/slug.py`, with its tests.

## Not doing
- Transliterating non-ASCII letters (they are separators, like punctuation).
- A maximum length.
- Uniqueness across articles.

## Constraints & assumptions
Standard library only (decisions.md).

## Risks & open questions
None open.
P
  if [ "$plan" = "full" ]; then cat > "$T/plan.md" <<'P'
# Plan — slugify

Build sequence: 01 only. One task, nothing parallel.

### Task 01 — slugify(title)
Goal:        A title becomes a URL-safe slug.
Consumes:    nothing
Produces:    `slugify(title: str) -> str` in `textutil/slug.py`
Acceptance:  SC1, SC2, SC3 and SC4 each hold, each asserted by a test in `tests/test_slug.py`.
Shape:       creates `textutil/slug.py` and `tests/test_slug.py`. One plain function; no new
             abstraction, and `textutil/titlecase.py` is not touched.
Mirrors:     `textutil/titlecase.py` for the module layout, the docstring and raising
             `ValueError`; `tests/test_titlecase.py` for the test layout.
Size:        XS
Status:      todo
P
  else printf '# Plan — slugify\n' > "$T/plan.md"; fi
  ws_commit "$R" "Title-casing, and the approved spec and plan for slugs"
}
