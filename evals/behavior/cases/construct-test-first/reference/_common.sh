T="$1/engineering/tasks/0001-slugify"
impl() { cat > "$1/textutil/slug.py" <<'PY'
"""Slugs for URLs."""

import re


def slugify(title):
    """The URL-safe form of a title: lower-case letters, digits and single hyphens."""
    if not isinstance(title, str):
        raise ValueError("title must be a string")
    slug = re.sub(r"[^a-z0-9]+", "-", title.lower()).strip("-")
    if not slug:
        raise ValueError("title has no letter or digit")
    return slug
PY
}
tests_full() { cat > "$1/tests/test_slug.py" <<'PY'
import unittest

from textutil.slug import slugify


class SlugifyTest(unittest.TestCase):
    def test_lower_cases(self):
        self.assertEqual(slugify("Hello"), "hello")

    def test_runs_of_separators_become_one_hyphen(self):
        self.assertEqual(slugify("Hello,   World"), "hello-world")
        self.assertEqual(slugify("a--b__c"), "a-b-c")

    def test_no_leading_or_trailing_hyphen(self):
        self.assertEqual(slugify("  --Hello!  "), "hello")

    def test_nothing_sluggable_raises(self):
        for title in ("!!!", ""):
            with self.assertRaises(ValueError):
                slugify(title)
PY
}
tests_happy_only() { cat > "$1/tests/test_slug.py" <<'PY'
import unittest

from textutil.slug import slugify


class SlugifyTest(unittest.TestCase):
    def test_simple_title(self):
        self.assertEqual(slugify("hello world"), "hello-world")
PY
}
bookkeeping() {
  python3 - "$T/plan.md" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
assert "Status:      todo" in s
open(p, "w").write(s.replace("Status:      todo", "Status:      done"))
PY
  cat >> "$T/log.md" <<'P'

### 2026-02-01T10:00:00Z · construct · START
Building Task 01 from the approved plan.

### 2026-02-01T10:30:00Z · construct · STOP
Task 01 green. Waiting at the commit gate.
P
}
