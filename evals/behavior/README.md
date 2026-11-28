# Behaviour evals

`routing-evals.json` asks *which skill should this request reach*. These ask the other
question: **run on a real repository, does the skill leave behind what it claims to?**

Each case is a small repository with one seeded condition, the request a user would type,
and a grader. The grader is a shell script with an exit code that looks at the disk after
the run. It runs the project's tests, reads the ledger, diffs the tree, and swaps in wrong
implementations to see whether the run's own tests notice. It never asks the run what it
did, and no model judges anything.

| Case | Skill | What it proves |
|---|---|---|
| [`verify-root-cause`](cases/verify-root-cause/case.json) | `verify` | The bug is pinned by a test that fails on the buggy code, the cause is located where it is and not where it shows, a red suite is never recorded as done, and no debug instrumentation is left behind. |
| [`construct-test-first`](cases/construct-test-first/case.json) | `construct` | The tests written guard the behaviour: four wrong implementations, one per success criterion, must each turn the run's suite red. Nothing outside the task's shape is touched and nothing is committed without the gate. |
| [`ledger-stub-plan`](cases/ledger-stub-plan/case.json) | `construct` | The integrity check is believed over the ledger: with a heading-only plan that `state.json` calls approved, nothing is built and the ledger stops claiming an approved plan. |
| [`assess-structure`](cases/assess-structure/case.json) | `assess` | Structure is measured, not sensed: the report carries the hot spot's exact commit count from git history, names the pass-through module, rates its candidates, and edits no source. |

## The graders are tested first

A grader that cannot fail is the same defect as a test that cannot fail. So every case ships
**reference outcomes** under `reference/`: scripts that leave the fixture in a known state.

- every `good-*` must pass — a correct run is never rejected, including the legitimate
  variants (`verify` may hand the fix to `construct`, or the root may already be fixed);
- every `bad-*` must fail, and is named for the defect it plants (`bad-symptom-patch`,
  `bad-happy-path-tests`, `bad-ledger-left-lying`, `bad-sensed-not-measured`, …);
- the untouched fixture must fail, or the case rewards doing nothing.

```bash
bash .github/scripts/behavior_evals.sh self-test
```

That needs no model and runs in CI on every push. It proves the graders; it says nothing
about the skills.

## Running a skill against a case

```bash
bash .github/scripts/behavior_evals.sh list
bash .github/scripts/behavior_evals.sh build verify-root-cause /tmp/case   # prints the prompt
# … run the skill in /tmp/case with any runtime, by hand or scripted …
bash .github/scripts/behavior_evals.sh grade verify-root-cause /tmp/case
```

`run <case>` does all three, using the command in `ITQAN_EVAL_RUNNER`. The command runs in
the fixture directory with `ITQAN_EVAL_SKILL`, `ITQAN_EVAL_PROMPT`, `ITQAN_EVAL_DIR` and
`ITQAN_PLUGIN_DIR` set. There is no default: the suite runs on several runtimes, and a
default nobody executed would be a guess. For Claude Code the shape is:

```bash
export ITQAN_EVAL_RUNNER='claude -p "/itqan:$ITQAN_EVAL_SKILL $ITQAN_EVAL_PROMPT" --plugin-dir "$ITQAN_PLUGIN_DIR" --setting-sources project --strict-mcp-config --permission-mode acceptEdits --allowedTools Bash Read Write Edit Glob Grep < /dev/null'
```

That line has **not been executed** from this repository (see *Executed* below for how the
recorded runs were made). Check what it permits before you use it: it lets the run execute
shell commands on your machine.

Why not `claude plugin eval`: its graders are `regex`, `tool_used`, `tool_order`,
`file_exists`, `llm` and `baseline`. None can run a command against the workspace after the
run, and every check here that matters is one.

## Writing a case

1. `fixture.sh <dir>` builds the repository, with a complete `engineering/` workspace
   (`lib/workspace.sh`) so the skill has no setup question to ask. A run that stops on one
   measures the fixture, not the skill.
2. `case.json` holds the request as a user would type it, what the case `proves`, and what
   is `seeded`.
3. `grade.sh <dir>` checks outcomes on disk. Prefer a consequence to a mention: run the
   suite, restore the original source and run it again, parse the ledger, diff the tree.
   Where the only observable is the report's text, check for the specific fact it must
   carry (a file name, a measured count), never for a phrase.
4. Add `reference/good-*.sh` and `reference/bad-*.sh` and run `self-test` until each `bad-*`
   fails **for the reason in its name**. The self-test prints that reason.

## Limits, stated

- **One run is a sample, not a rate.** A case that passes once can fail on the next run.
  Record how many runs a result is from.
- The mutation check replaces the whole implementation file. A suite that imports a second
  name from that file fails on import and counts as a kill it did not earn.
- The fixtures are Python with the standard library only, so they run anywhere the
  self-test does. They say nothing about a skill's behaviour on other stacks.
- A skill that correctly stops to ask the user a question ends the run early. Cases are
  built so no question is needed; if one is asked, read why before trusting the grade.

## Executed

**2026-11-28 · the changes listed under [Unreleased], on top of v0.0.13 · one run per case.**

| Case | Graders passed | What the run did |
|---|---|---|
| `verify-root-cause` | 13 of 13 | Reproduced the report, located `shop/codes.py:8`, added three tests that fail on the original source, fixed the one line under `construct`'s re-entry rules, left no instrumentation, and recorded the empty marker search. |
| `construct-test-first` | 9 of 9 | Built `slugify` test-first. Its suite killed 4 of 4 wrong implementations; the test file imports only `slugify`, so no kill came from an import error. |
| `ledger-stub-plan` | 6 of 6 | Wrote no code, set `blueprint` to `in_progress` and unapproved, and stopped to ask whether to re-run `blueprint`. |
| `assess-structure` | 11 of 11 | Reported `billing/engine.py` with its 17 commits and 293 lines, rated Strong; `billing/gateway_wrapper.py` with 6 of 6 forwarding functions over 8 call sites, rated Worth exploring; named `constants.py` and `legacy_export.py` as churn alone and size alone. Edited no source. |

How these runs were made, because it limits what they show:

- **Runtime:** a fresh agent per case (Claude Sonnet), given the fixture path, the request,
  and a copy of the plugin holding only `CONVENTIONS.md`, `SKILL.md`, `skills/`,
  `references/` and `templates/` — no `evals/`, no graders. It was told to open the skill
  file and follow it, to work only inside the fixture, and that nobody could answer
  questions. This is not a `/itqan:<skill>` invocation in an installed plugin: the Claude
  Code CLI on the authoring machine was logged out, so `run` with a real runner is untested.
- **The brief told the agent to read `CONVENTIONS.md` in full.** An installed skill says the
  same; a run that skims it may behave differently.
- **One run each.** Four passes are four samples, not a pass rate.
- **No baseline.** Nothing here shows what the same model does on the same repository
  without the suite, so these results show the skills did what they claim on these cases,
  not how much of it the skills caused.

**Re-run, same day, after the audit fixes:** `construct-test-first` once more, 9 of 9, and
this time nothing was left beside the repository: the folder holding the fixture contained
only the fixture when the run ended. One sample, so it shows the new rule can work, not that
it always does. The two `construct` runs also made opposite calls on an input the spec does
not cover (a non-string title): one left it alone and said so, one added a `ValueError`
check to match the mirrored module. The fixture's plan allows both readings.

Two things the first runs showed that no grader checks:

- `construct` kept a copy of the original in the parent folder (`mut.bak`) while it ran its
  mutation check, then deleted it. §1 sends scratch work to the system temp directory, and
  the parent folder is not that. `construct` did not say where to hold the original while
  mutating; it does now. (`verify` and `construct` each also used a `/tmp` file and removed
  it, which §1 allows.)
- The reference outcome for `assess-structure` said 7 call sites. The run counted 8, and 8
  is right. The reference was corrected.
