#!/usr/bin/env bash
# Builds the fixture repo into $1 (an empty directory).
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/../../lib/workspace.sh"
R="$1"; mkdir -p "$R/shop" "$R/tests"; ws_git_init "$R" task/0001-discount-codes

cat > "$R/shop/__init__.py" <<'PY'
PY
cat > "$R/shop/codes.py" <<'PY'
"""Discount codes: what a customer may type, and what it is worth."""

DISCOUNTS = {"SAVE10": 10, "VIP25": 25}


def normalize_code(code):
    """Canonical form of a discount code as a customer typed it."""
    return code.strip()


def lookup_discount(code):
    """Percent off for a code, or 0 when the code is unknown or absent."""
    if not code:
        return 0
    return DISCOUNTS.get(normalize_code(code), 0)
PY
cat > "$R/shop/cart.py" <<'PY'
"""A cart of priced lines. All money is integer cents."""

from shop.codes import lookup_discount


class Cart:
    def __init__(self):
        self._lines = []

    def add(self, price_cents, quantity=1):
        if price_cents < 0 or quantity < 1:
            raise ValueError("price must be >= 0 and quantity >= 1")
        self._lines.append((price_cents, quantity))

    def subtotal(self):
        return sum(price * quantity for price, quantity in self._lines)

    def total(self, code=None):
        subtotal = self.subtotal()
        percent = lookup_discount(code)
        return subtotal - (subtotal * percent) // 100
PY
cat > "$R/shop/receipt.py" <<'PY'
"""Renders a cart as the text a customer sees."""


def _money(cents):
    return "%d.%02d" % (cents // 100, cents % 100)


def render_receipt(cart, code=None):
    lines = ["Subtotal: " + _money(cart.subtotal())]
    total = cart.total(code)
    if total != cart.subtotal():
        lines.append("Discount: -" + _money(cart.subtotal() - total))
    lines.append("Total: " + _money(total))
    return "\n".join(lines)
PY
cat > "$R/tests/__init__.py" <<'PY'
PY
cat > "$R/tests/test_codes.py" <<'PY'
import unittest

from shop.codes import lookup_discount, normalize_code


class CodesTest(unittest.TestCase):
    def test_known_code(self):
        self.assertEqual(lookup_discount("SAVE10"), 10)

    def test_unknown_code_is_worth_nothing(self):
        self.assertEqual(lookup_discount("NOPE"), 0)

    def test_surrounding_spaces_are_ignored(self):
        self.assertEqual(normalize_code("  VIP25 "), "VIP25")

    def test_absent_code(self):
        self.assertEqual(lookup_discount(None), 0)
PY
cat > "$R/tests/test_cart.py" <<'PY'
import unittest

from shop.cart import Cart


class CartTest(unittest.TestCase):
    def test_total_without_code(self):
        cart = Cart()
        cart.add(1000, 2)
        self.assertEqual(cart.total(), 2000)

    def test_total_with_code(self):
        cart = Cart()
        cart.add(1000, 2)
        self.assertEqual(cart.total("SAVE10"), 1800)

    def test_rejects_negative_price(self):
        with self.assertRaises(ValueError):
            Cart().add(-1)
PY
cat > "$R/tests/test_receipt.py" <<'PY'
import unittest

from shop.cart import Cart
from shop.receipt import render_receipt


class ReceiptTest(unittest.TestCase):
    def test_receipt_with_code(self):
        cart = Cart()
        cart.add(1000, 2)
        self.assertEqual(
            render_receipt(cart, "SAVE10"),
            "Subtotal: 20.00\nDiscount: -2.00\nTotal: 18.00",
        )

    def test_receipt_without_code(self):
        cart = Cart()
        cart.add(250, 1)
        self.assertEqual(render_receipt(cart), "Subtotal: 2.50\nTotal: 2.50")
PY

ws_seed_root "$R" "Python 3 · standard library only" "python3 -m unittest discover -s tests" \
  "snake_case; one module per concern under shop/; money is integer cents; bad input raises ValueError" \
  "discount code — the text a customer types to get a percentage off; canonical form is upper case, no surrounding spaces. Code: \`normalize_code\`"
ws_seed_task "$R" 0001-discount-codes "Discount codes on the cart and the receipt" "in-progress (verify)" '{
  "task": "0001-discount-codes",
  "title": "Discount codes on the cart and the receipt",
  "role": "senior",
  "status": "in-progress",
  "mode": { "agents": "single", "loop": "step", "commits": "gate" },
  "phases": {
    "define":    { "status": "done", "validated": true, "approved": true, "artifact": "spec.md" },
    "blueprint": { "status": "done", "validated": true, "approved": true, "artifact": "plan.md" },
    "construct": { "status": "done", "validated": true, "artifact": null },
    "verify":    { "status": "todo", "validated": false, "artifact": null },
    "inspect":   { "status": "todo", "validated": false, "artifact": null },
    "release":   { "status": "todo", "validated": false, "artifact": null }
  }
}'
T="$R/engineering/tasks/0001-discount-codes"
cat > "$T/spec.md" <<'P'
# Discount codes on the cart and the receipt

## Objective
A customer can type a discount code at checkout and see the reduced total on the receipt.

## Build ambition
MVP.

## Success criteria
- SC1: a known code reduces the cart total by its percentage, in integer cents, rounded down.
- SC2: an unknown or absent code leaves the total unchanged.
- SC3: codes are matched case-insensitively and ignore surrounding spaces: `save10`,
  `Save10` and ` SAVE10 ` are all the code SAVE10.
- SC4: the receipt shows Subtotal, a Discount line only when one applies, and Total.

## Scope
`shop/codes.py`, `shop/cart.py`, `shop/receipt.py` and their tests.

## Not doing
- Stacking more than one code.
- Expiry dates or per-customer limits.

## Constraints & assumptions
Standard library only (decisions.md).

## Risks & open questions
None open.
P
cat > "$T/plan.md" <<'P'
# Plan — discount codes

Build sequence: 01 codes → 02 cart total → 03 receipt.

### Task 01 — Look up a discount code
Goal:        A typed code resolves to its percentage.
Consumes:    nothing
Produces:    `lookup_discount(code) -> int`, `normalize_code(code) -> str`
Acceptance:  SC2 and SC3 hold for `lookup_discount`.
Shape:       creates `shop/codes.py`; plain functions over a module-level table.
Mirrors:     none exists yet; this is the first module in the package.
Size:        XS
Status:      done

### Task 02 — Apply the code to the cart total
Goal:        `Cart.total(code)` returns the discounted total.
Consumes:    Task 01
Produces:    `Cart.total(code=None) -> int`
Acceptance:  SC1 holds.
Shape:       edits `shop/cart.py`.
Mirrors:     `shop/codes.py` for naming and docstring style.
Size:        XS
Status:      done

### Task 03 — Show it on the receipt
Goal:        The receipt shows the discount and the total.
Consumes:    Task 02
Produces:    `render_receipt(cart, code=None) -> str`
Acceptance:  SC4 holds.
Shape:       creates `shop/receipt.py`.
Mirrors:     `shop/cart.py`.
Size:        XS
Status:      done
P
ws_commit "$R" "Discount codes: lookup, cart total, receipt"
