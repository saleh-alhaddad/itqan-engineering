# Workspace bootstrap & access playbook

Referenced by CONVENTIONS §20.1 and by `engineer`'s startup, which every other skill's
bootstrap follows (§1). Use this when the `engineering/` workspace must be created,
repaired, or the runtime blocks writes.

## 1 · What must exist on disk

**§20.2's required-artifacts table is the list; it is not repeated here**, because a second
copy drifts from the first. The bootstrap script creates the part of it that exists before
any phase runs: the four root files, and for a task its `log.md`, `intake.md` and
`state.json`. The task's `index.md` row is written by the run, not the script.

A ledger phase is `done` only when its file is on disk (§20.2). Missing-but-marked-done ⇒
downgrade to `in_progress` and repair it under §5's rule: a rebuilt spec, plan, intake or
waiver comes back unapproved, and evidence is re-run, never rebuilt from chat or memory.

## 2 · When writes are blocked (sandbox / admin policy)

Probe first with **file tools, not shell**: write `<engineering>/.write_probe`, confirm it
exists, delete it. Real write, really verified (§14) — no shell, no platform assumption.
Shell-only runtime? Use the detected platform's syntax (§9): `touch`/`&&` do not exist on
PowerShell or `cmd.exe`. **A command-not-found is not a permission denial** — fix the syntax
and re-probe before concluding anything is blocked.

If genuinely blocked, **stop** and tell the user which path is blocked, then offer in order:

**a. Approval card** — retry the write via shell so the runtime shows its approval card
(Cursor: the Auto-review card). Say exactly: *"Cursor blocked writes to `<path>` — approve
the next command in the approval card to continue."*

**b. Grant the path durably** — print the snippet for the user to add:
```jsonc
// .cursor/sandbox.json
{ "additionalReadwritePaths": ["<absolute engineering/ path>"] }
```
(Other runtimes: their equivalent allow-list; name the file if known, otherwise say so.)

**c. Bootstrap script** — instantiate the template matching the detected platform (§9) —
`templates/bootstrap-engineering-workspace.sh.tmpl` on POSIX,
`templates/bootstrap-engineering-workspace.ps1.tmpl` on Windows — into a **writable** repo
(e.g. `<repo>/scripts/`), show it to the user, run it with their approval. Idempotent — safe
to re-run; preferred for bulk creation.

After any route succeeds: **list the directory and confirm the files** before claiming
anything was created (§14). Record the working route in `profile.md` → `Agent access:`.

**A path the user sent can be locked, not sandboxed** (§20.1): another owner, a read-only
or unmounted volume, an operating-system privacy control over that folder. Routes a–c do
not fix those. Quote the error, and offer: unlock it and re-probe · send another path · use
the repo instead. Never relocate on your own.

The script's files are heading-only stubs. In an `obsidian` workspace each gets its
properties block on the first write into it (§20.3).

## 3 · Placement & exposure reminder

One-time choices, asked together at first run and never re-asked (§20.1, recorded per
§4) — after looking where a chosen workspace would already be: the repo, its parent, and
the registry at `<home>/itqan/workspaces.md`. **Where:** inside the repo, in an Obsidian
vault the user sends, or at any other path they send (the parent folder of several repos
and a `docs/` repo hosting it are common). **Exposure:** decided by what git says about the
final path. Inside a repo, committed (team-visible through git) or gitignored (private to
this machine); in none, outside-the-repo. This decides who else can read the user's specs
and intake records, so it is asked, never assumed. **Format:** Obsidian notes for a vault,
plain files otherwise (§20.3).

Record the absolute path in `profile.md` under `engineering/ at:`, the answers under
`Workspace exposure:` and `Workspace format:`, which repo plays **workspace host** in the
profile's repo roles, and, for a workspace outside the repo, its row in the registry.
