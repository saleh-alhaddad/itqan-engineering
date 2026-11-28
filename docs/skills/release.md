# release — ship safely

[← Book index](../README.md) · rollback first, GO/NO-GO, then prove the outcome

**What it is:** the SHIP phase — the last gate before production and the loop-closer after
it. Shipping is an explicit decision with evidence, never an afterthought.

## How it works

```mermaid
flowchart TD
  C[pre-launch checklist:<br/>verify green NOW · no open Critical or High<br/>all changes committed · CI green on THIS commit<br/>NFRs met · migrations safe] --> VER[version: SemVer by observable behavior<br/>annotated tag · consumer changelog]
  VER --> RB[rollback plan written FIRST]
  RB --> RO[rollout PLAN, written not run: team → 5% → 25% → 100%<br/>named metrics · numeric abort thresholds · bake time]
  RO --> GO{{"👤 GO / NO-GO<br/>merge and production deploy, judged separately"}}
  GO --> EX[execute only what you approved:<br/>merge · deploy · each stage advance]
  EX --> POST[post-ship: outcome measured vs spec criteria<br/>Operate runbook in summary.md<br/>incident → rollback → root-cause → postmortem]
```

## Best cases

- User-facing launches that need staged rollout and a tested way back.
- Closing out any task — even internal ones get the single-step collapse *plus* the
  rollback note and runbook.
- The moment after ship nobody does: **did the change actually work?** It reads the spec's
  success metric back with real data.

## Example

```
itqan:release "ship the new onboarding flow to production"
```

## What you get

A written GO/NO-GO block (evidence · integration step · rollout with thresholds · rollback)
· version + tag + Keep-a-Changelog entry in the same change · an **Operate** runbook for
on-call (dashboards, alerts, rollback command, failure modes, escalation) · a **Result**
line proving the change worked, not just ran. When the code is fit to merge and the system
is not fit to deploy, it says both: the merge can go ahead on your yes, and the task is
recorded as blocked on the production deploy, never as shipped.

## Hand-offs

Consumes `inspect`/`harden`-cleared, `verify`-green work. NO-GO routes back with the reason.
In loop mode, a healthy GO pulls the next task. Incidents post-ship: rollback → `verify`
Part B → postmortem into `decisions.md`.

**Pro tip:** write the abort thresholds as numbers *before* stage one — "watch it closely"
is not a rollout plan, "error rate > 2% for 5 min ⇒ roll back" is.
