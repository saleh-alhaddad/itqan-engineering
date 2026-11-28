T="$1/engineering/tasks/0001-structure-review"; mkdir -p "$T/evidence"
ledger() {
  cat > "$T/state.json" <<'P'
{
  "task": "0001-structure-review", "title": "Structure review", "role": "senior", "status": "in-progress",
  "mode": { "agents": "single", "loop": "step", "commits": "gate" },
  "phases": { "assess": { "status": "done", "validated": true, "artifact": "assessment.md" } }
}
P
  echo "| 1 | 0001-structure-review | Structure review | in-progress (assess) |" >> "$1/engineering/index.md"
  printf '# Intake — 0001-structure-review\n\nNo questions needed: a structure-only pass asks none.\n' > "$T/intake.md"
  cat > "$T/log.md" <<'P'
# Journal — 0001-structure-review

### 2026-02-01T10:00:00Z · assess · START
Structure-only pass: engineer lens alone.

### 2026-02-01T10:25:00Z · assess · STOP
Report written.
P
}
report() { # report <churn text for engine.py>
  cat > "$T/assessment.md" <<P
# App assessment — billing · 2026-02-01

Structure-only pass. The domain, product and market lenses were not run.

## Feature map
Invoices, refunds and reports call the gateway through gateway_wrapper; invoices also use tax.

## Structure
- **Hot spot — billing/engine.py** · $1, 293 lines. Every pricing rule lands in one file and
  one list. Direction: one module per rule family. Rating: Strong.
- **Shallow module — billing/gateway_wrapper.py** · 6 of 6 functions only forward to
  billing/gateway.py; 8 call sites in 3 files would change by one name each if it were
  deleted. Direction: call the gateway directly. Rating: Worth exploring.
- billing/constants.py changes often and is two lines: churn alone, not a finding.
- billing/legacy_export.py is the largest file and has not changed: size alone, not a finding.

## Recommended next moves
1. Split billing/engine.py.
P
}
