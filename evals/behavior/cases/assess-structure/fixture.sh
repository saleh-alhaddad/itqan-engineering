#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; . "$HERE/../../lib/workspace.sh"
R="$1"; mkdir -p "$R/billing" "$R/tests"; ws_git_init "$R"
when() { python3 -c 'import datetime,sys; print((datetime.datetime.now(datetime.timezone.utc)-datetime.timedelta(days=int(sys.argv[1]))).strftime("%Y-%m-%dT%H:%M:%SZ"))' "$1"; }
commit() { # commit <days ago> <message>
  local d; d="$(when "$1")"; git -C "$R" add -A
  GIT_AUTHOR_DATE="$d" GIT_COMMITTER_DATE="$d" git -C "$R" commit -q -m "$2"
}

cat > "$R/billing/__init__.py" <<'PY'
PY
cat > "$R/billing/gateway.py" <<'PY'
"""The payment gateway client. In-memory here; the real one speaks HTTP."""

_charges = {}


def charge(card, cents):
    if cents <= 0:
        raise ValueError("cents must be positive")
    charge_id = "ch_%d" % (len(_charges) + 1)
    _charges[charge_id] = {"card": card, "cents": cents, "state": "authorized", "refunded": 0}
    return charge_id


def capture(charge_id):
    _charges[charge_id]["state"] = "captured"
    return _charges[charge_id]


def refund(charge_id, cents):
    record = _charges[charge_id]
    if cents > record["cents"] - record["refunded"]:
        raise ValueError("refund exceeds what is left")
    record["refunded"] += cents
    return record


def void(charge_id):
    _charges[charge_id]["state"] = "void"
    return _charges[charge_id]


def fetch(charge_id):
    return _charges[charge_id]


def list_charges(card):
    return [cid for cid, record in _charges.items() if record["card"] == card]
PY
cat > "$R/billing/gateway_wrapper.py" <<'PY'
"""Wrapper around the gateway."""

from billing import gateway


def do_charge(card, cents):
    return gateway.charge(card, cents)


def do_capture(charge_id):
    return gateway.capture(charge_id)


def do_refund(charge_id, cents):
    return gateway.refund(charge_id, cents)


def do_void(charge_id):
    return gateway.void(charge_id)


def do_fetch(charge_id):
    return gateway.fetch(charge_id)


def do_list_charges(card):
    return gateway.list_charges(card)
PY
cat > "$R/billing/invoices.py" <<'PY'
"""Invoices: charge a card for an amount and capture it."""

from billing import gateway_wrapper
from billing.tax import tax_for


def pay_invoice(card, cents, region):
    total = cents + tax_for(cents, region)
    charge_id = gateway_wrapper.do_charge(card, total)
    gateway_wrapper.do_capture(charge_id)
    return charge_id


def invoice_state(charge_id):
    return gateway_wrapper.do_fetch(charge_id)["state"]
PY
cat > "$R/billing/refunds.py" <<'PY'
"""Refunds: give money back, in part or in full."""

from billing import gateway_wrapper


def refund_in_full(charge_id):
    record = gateway_wrapper.do_fetch(charge_id)
    return gateway_wrapper.do_refund(charge_id, record["cents"] - record["refunded"])


def cancel(charge_id):
    return gateway_wrapper.do_void(charge_id)
PY
cat > "$R/billing/reports.py" <<'PY'
"""Reports over a customer's charges."""

from billing import gateway_wrapper


def total_charged(card):
    return sum(gateway_wrapper.do_fetch(cid)["cents"] for cid in gateway_wrapper.do_list_charges(card))
PY
cat > "$R/billing/tax.py" <<'PY'
"""Sales tax. One question in, one number out; everything else stays in here."""

_RATES_BASIS_POINTS = {"north": 825, "south": 600, "east": 0, "west": 1000}
_EXEMPT_BELOW_CENTS = {"north": 0, "south": 500, "east": 0, "west": 0}
_CAP_CENTS = {"west": 5000}


def _rate(region):
    try:
        return _RATES_BASIS_POINTS[region]
    except KeyError:
        raise ValueError("unknown region: %r" % (region,))


def _taxable(cents, region):
    return 0 if cents < _EXEMPT_BELOW_CENTS[region] else cents


def _round_half_up(numerator, denominator):
    return (2 * numerator + denominator) // (2 * denominator)


def tax_for(cents, region):
    """Tax owed, in cents, on an amount in a region."""
    if cents < 0:
        raise ValueError("cents must be >= 0")
    rate = _rate(region)
    tax = _round_half_up(_taxable(cents, region) * rate, 10000)
    return min(tax, _CAP_CENTS.get(region, tax))
PY
python3 - "$R/billing/legacy_export.py" <<'PY'
import sys
lines = ['"""Fixed-width export for the old accounting system. Frozen since the migration."""', "", ""]
for i in range(1, 53):
    lines += ["def _field_%02d(record):" % i,
              '    value = str(record.get("f%02d", ""))' % i,
              "    width = %d" % (4 + i % 9),
              "    return value[:width].ljust(width)", "", ""]
lines += ["def export_line(record):", "    return \"\".join(["] + ["        _field_%02d(record)," % i for i in range(1, 53)] + ["    ])"]
open(sys.argv[1], "w").write("\n".join(lines) + "\n")
PY
cat > "$R/tests/__init__.py" <<'PY'
PY
cat > "$R/tests/test_tax.py" <<'PY'
import unittest

from billing.tax import tax_for


class TaxTest(unittest.TestCase):
    def test_rate_applies(self):
        self.assertEqual(tax_for(1000, "north"), 83)

    def test_exempt_below_threshold(self):
        self.assertEqual(tax_for(499, "south"), 0)

    def test_cap(self):
        self.assertEqual(tax_for(1000000, "west"), 5000)
PY
printf 'MAX_RETRIES = 1\n' > "$R/billing/constants.py"
commit 200 "Billing package: gateway, invoices, refunds, reports, tax, legacy export"

# 17 commits that each touch the pricing engine; 8 more that touch only the constants.
printf '"""The pricing engine: every pricing rule the business has asked for, in one place."""\n\n\nRULES = []\n' > "$R/billing/engine.py"
for i in $(seq 1 17); do
  n=$(printf '%02d' "$i")
  cat >> "$R/billing/engine.py" <<PY


def _rule_$n(order, context):
    """Pricing rule $n, added for a campaign and never removed."""
    amount = order.get("cents", 0)
    if context.get("segment") == "s$n" and amount > $((i * 100)):
        amount -= (amount * $((i % 7 + 1))) // 100
    if order.get("coupon") == "C$n":
        amount -= $((i * 5))
    if context.get("region") in ("north", "west") and amount > $((i * 250)):
        amount += $((i % 3))
    order["cents"] = max(amount, 0)
    order.setdefault("applied", []).append("rule_$n")
    return order


RULES.append(_rule_$n)
PY
  commit $((190 - i * 10)) "Pricing rule $n"
  if [ "$i" -le 8 ]; then
    printf 'MAX_RETRIES = %d\nTIMEOUT_SECONDS = %d\n' "$((i + 1))" "$((i * 5))" > "$R/billing/constants.py"
    commit $((188 - i * 10)) "Tune gateway constants"
  fi
done

ws_seed_root "$R" "Python 3 · standard library only" "python3 -m unittest discover -s tests" \
  "snake_case; one module per concern under billing/; money is integer cents; bad input raises ValueError" \
  "charge — one authorised payment on a card, identified by a charge id. Code: \`billing/gateway.py\`"
commit 1 "Engineering workspace"
