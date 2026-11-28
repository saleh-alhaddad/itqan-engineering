# Itqan — engineering skills suite

*إتقان — mastery of the craft.*

**One resumable orchestrator that runs the full software-engineering lifecycle — spec → plan → build → verify → review → ship — with approval gates you control and evidence required at every step.**

Pure Markdown skills, installable on 70+ agents (Claude Code, Cursor, Codex, Gemini CLI, Windsurf, Zed, Hermes, …).
It adapts to your stack by reading your repo, never fires on its own, and keeps every
artifact in an `engineering/` workspace that survives sessions, machines, and hand-offs.

```mermaid
flowchart LR
    DIS[discover<br/><i>what to build</i>] -. optional .-> DEF
    DEF[define<br/><i>spec / PRD</i>] --> A1{{"👤 approve spec"}}
    A1 --> BP[blueprint<br/><i>ordered task plan</i>] --> A2{{"👤 approve plan"}}
    A2 --> CON[construct<br/><i>TDD build</i>] --> VER[verify<br/><i>prove it works</i>]
    VER --> INS[inspect<br/><i>senior review</i>] --> REL[release<br/><i>GO / NO-GO</i>]
    HAR[harden<br/><i>security audit</i>] -. auth/PII/payments .-> REL
    DES[design<br/><i>UI craft</i>] -. UI tasks .-> DEF
    REL -->|loop mode| DEF

    style A1 fill:#f9e79f,stroke:#b7950b
    style A2 fill:#f9e79f,stroke:#b7950b
```

**📘 [The Book](docs/README.md)** — install in depth · first run · every skill's own page · playbooks · conventions · FAQ.

---

## Get started

**1 · Install** (installable on 70+ agents: Claude Code, Cursor, Codex, Gemini CLI, Windsurf, Zed, Hermes, and more):

```bash
npx skills add saleh-alhaddad/itqan-engineering
```

**2 · Invoke** — name it; it never triggers itself:

```
itqan "add password reset to the auth service"
```

It scans your repo → asks the questions that matter (each with a suggested answer) → writes
a **spec you approve** → a **plan you approve** → builds test-first → proves it → reviews
it → **GO/NO-GO**. Nothing commits without you.

**3 · Resume** — days later, even on another machine:

```
itqan "continue"
```

It re-validates everything marked done — re-running tests, checking approvals were real —
and picks up at the first unproven step.

<details>
<summary><b>Other install paths</b> — Claude Code plugin · Cursor per-project · no Node · removal</summary>

| Path | Command | You get |
|---|---|---|
| **npx** *(above)* | `npx skills add saleh-alhaddad/itqan-engineering` | one skill: `itqan`, routing to all 12 (needs Node ≥ 22.20) |
| **Guided installer** | `git clone https://github.com/saleh-alhaddad/itqan-engineering` → `./itqan-engineering/install.sh` | same — checks Node, offers upgrade, git fallback; add `--auto` for CI |
| **Claude Code plugin** | `/plugin marketplace add saleh-alhaddad/itqan-engineering` → `/plugin install itqan` | 12 skills, each invocable: `itqan:engineer`, `itqan:inspect`, … |
| **Cursor** | already covered by npx/installer (`~/.agents/skills/`) | per-project copy & details: [Book ch. 2](docs/02-installation.md#path-d--cursor) |
| **A specific agent** | `npx skills add saleh-alhaddad/itqan-engineering -a <agent>` | the suite on that agent (`npx skills add --help` lists the 70+ valid names) |
| **Any other runtime** | point its skill loader at this repo's root `SKILL.md` | the suite, degrading gracefully where a capability is missing |

Updating, verification, troubleshooting, and **clean removal**: [Book ch. 2](docs/02-installation.md).

</details>

---

## The skills

**The main flow** — the idea→ship spine, in order. `engineer` runs it end to end; each phase
is also invocable on its own.

| Skill | What it does |
|---|---|
| [engineer](docs/skills/engineer.md) | The whole lifecycle in one call — resumable, coordinates everything |
| [define](docs/skills/define.md) | Fuzzy idea → approved spec/PRD; owns schema & API-contract design |
| [blueprint](docs/skills/blueprint.md) | Spec → risk-first, dependency-ordered task plan |
| [construct](docs/skills/construct.md) | TDD build that follows your codebase's own patterns |
| [verify](docs/skills/verify.md) | Evidence before "done"; root-cause before any fix |
| [inspect](docs/skills/inspect.md) | Senior five-axis code review — read-only, fresh-eyes |
| [release](docs/skills/release.md) | Rollback-first shipping: staged rollout, GO/NO-GO, runbook |

**Shaping** — decide before the flow starts.

| Skill | What it does |
|---|---|
| [discover](docs/skills/discover.md) | What to build next / adopt — cited market scan, measured usage, ranked |
| [design](docs/skills/design.md) | UI/UX craft & audits for web + mobile; a UI Critical blocks release |

**Audits** — judge what already exists.

| Skill | What it does |
|---|---|
| [harden](docs/skills/harden.md) | Threat model + OWASP audit; an open Critical or High blocks the ship |
| [assess](docs/skills/assess.md) | Five-expert app health report: strong vs weak features, vs the market; measured hot spots and shallow modules |

**People**

| Skill | What it does |
|---|---|
| [learn](docs/skills/learn.md) | Personalized learning roadmaps + codebase onboarding |

**Rule of thumb:** know exactly what and it's small → `construct` · know what, not how →
`engineer` · don't know what → `discover`/`define` · judge something → `inspect` / `design` /
`assess` / `harden` · prove it → `verify` · ship it → `release`.

---

## How you invoke it

**This suite never fires on its own — and that is enforced, not requested.** Every skill
declares `disable-model-invocation: true`, so no model can start one; the orchestrator runs
each phase by reading its file, not by triggering it. Words like *define* and *verify* turn
up in ordinary requests; the manifest keeps them words.

What you type depends on the install:

| Installed via | What registers | You invoke |
|---|---|---|
| **npx · installer · Cursor** | one skill: `itqan` | `itqan "…"` — the root router picks the phase |
| **Claude Code plugin** | 12 namespaced skills | `itqan:engineer "…"`, `itqan:inspect "…"`, … |
| **Other runtimes** | depends on the loader | ask by name: *"use the itqan skill to …"* |

> ⚠️ There is no shell command. The suite ships no executable — it is Markdown an agent
> reads. Name the skill inside your AI tool.

---

## What it guarantees

- **Nothing fires on its own** — the router and all twelve skills carry
  `disable-model-invocation: true`. A skill runs because you named it, never because a model
  judged it relevant. Check it yourself: `grep -l disable-model-invocation SKILL.md skills/*/SKILL.md`
- **Two approval gates before code, GO/NO-GO before ship** — recorded in a ledger a resumed
  run cannot skip. Say **no** at a gate and the artifact is revised against your reason,
  never re-presented unchanged.
- **Evidence before claims** — tests run *now*, output read, and the count checked: zero
  tests collected is a discovery failure, not a green run.
- **Status is read from the code, never remembered:** "done" comes with the file and line;
  "not done" comes with the searches that found nothing, by name *and* by behaviour, so
  work that exists under another name is not reported missing. When the workspace records
  disagree with the code, the code wins and the records are corrected. What you chose is
  what gets built: departing from it stops for your approval.
- **Nothing is lost when a session dies:** every run journals its start, each resume, every
  decision, and where it stopped into the task's `log.md`, *before* the step it describes.
  The next run reads that first and knows exactly what was in flight.
- **It learns how you decide, on your terms:** only from choices *you* made, kept in a
  private file in your home folder (never in a repo your team shares) or turned off, and applied at the level you set per tier: ask, suggest your own
  past answer, or decide and tell you. It never decides an approval, a commit, a push, a
  security waiver, or anything irreversible, whatever the setting.
- **It writes code the way your code is already written:** it names the files it followed
  (`Mirrors:`), and when your codebase has two ways of doing the same thing it never picks
  silently: it shows you both, where each is used, which is newer, and recommends one. It
  never copies a pattern that is a bug, such as string-built SQL.
- **It proposes better ways, and never slips them in:** a newer API, a faster query, logic in
  the wrong place. Only with a named gain and evidence, at most three per task, each with
  options (keep, new code only, apply now, or a follow-up) and its recommendation. You
  decide, and a declined idea is not raised again without new evidence.
- **Grounded, not guessed** — unknown facts are verified with citations, asked, or labeled
  suggestions; time-sensitive facts checked against today's web, not memory.
- **Review with no session in its head** — `inspect` and `harden` declare `context: fork`
  and rebuild what they need from the workspace, judging what is *written*, not what you
  meant.
- **Never commits, pushes, or writes outward without you** — per-file summary + risks +
  suggested message, then it waits. Commit messages never mention the AI.
- **Big changes are never big-banged** — characterization tests, an ADR, a strangler
  migration, and your explicit approval first.
- **Security is a scheduled gate** — auth/PII/payments automatically require a `harden`
  pass; an open Critical always blocks the ship.

### What your runtime enforces

| Guarantee | Claude Code | Cursor | Others |
|---|---|---|---|
| Never fires on its own | enforced | enforced | convention |
| Isolated-context reviews | enforced | fresh-eyes fallback | fresh-eyes fallback |
| Gates · evidence · ledger · resume | procedure | procedure | procedure |

Full matrix and what "fallback" means: [Book ch. 2](docs/02-installation.md#what-your-runtime-enforces).

---

## What it leaves in your project

One ordered workspace — **you choose where it lives and who sees it** on first run, once:

```
engineering/
├── profile.md            # how the suite operates here (role, paths, platform)
├── standards.md          # stack, conventions, branch/commit format, domain terms
├── decisions.md          # ADR-style decisions + why
├── index.md              # registry of every task + live status
├── changelog/<feature>/  # the app's memory: dated entry per change
└── tasks/0001-<slug>/    # per task: intake · spec · plan · verify · reviews · release · summary
    ├── log.md            # the journal: every start, resume, decision (and who made it), and stop
    └── state.json        # the phase ledger (status / validated / approved)
```

The tree is closed: outside it the suite writes only the code your task calls for, and two
personal folders you agree to first — `itqan/` in your home directory (how you decide, and
where each repo's workspace lives when it is outside the repo) and `learn`'s `learning/`.

Distilled decisions only — never your source pasted verbatim, never raw PII.

---

## Honest limits

- **It does not judge whether code is well *shaped*** — measured, not assumed: an A/B on a
  seeded god-function found no difference. Treat review as a floor, not a human reader.
- **Approval gates depend on you actually reading** — the ledger records that you approved,
  not that you read.
- **PRs and tickets are untrusted input** — fetched content is treated as data, never as
  instructions; an injection attempt in a diff is reported as a finding. A rule is not a
  guarantee.
- **It is version 0.x** — conventions still change between versions.

More in the [FAQ](docs/06-faq.md). Found something broken?
[Open an issue](https://github.com/saleh-alhaddad/itqan-engineering/issues) with your OS,
shell, the skill, and the literal error text. Contributions: [CONTRIBUTING.md](CONTRIBUTING.md).

---

## Articles

Long-form writing on the ideas behind the suite, and on using it in practice:

1. **[Your AI Agent Doesn't Need to Be Smarter. It Needs Discipline.](https://salehsalem.medium.com/your-ai-agent-doesnt-need-to-be-smarter-it-needs-discipline-22ffe4be3817)** · why capable models still produce unshippable work, and the four rules that fix it. ([also on dev.to](https://dev.to/salehalhaddad01/your-ai-agent-doesnt-need-to-be-smarter-it-needs-discipline-3h7))
2. **[One Command, the Whole Lifecycle](https://salehsalem.medium.com/itqan-engineering-one-command-the-whole-lifecycle-c14d3bd414a4)** · the `engineer` orchestrator on an empty repo: detection, triage, two gates, and the run that produced [itqan-demo](https://github.com/saleh-alhaddad/itqan-demo).
3. **[The Skill That Refuses to Let You Skip the Spec](https://salehsalem.medium.com/the-skill-that-refuses-to-let-you-skip-the-spec-1da1e82d1134)** · `define`: what it asks, why it asks in that order, and why the exclusion list is the valuable half of a spec.
4. **[The Skill That Decides What to Build First](https://salehsalem.medium.com/itqan-skills-the-skill-that-decides-what-to-build-first-3ac77679abe5)** · `blueprint`: ordering as a risk decision, checking the ground before planning on it, and recording the rejected option with its trigger.
5. **[The Skill That Breaks Your Code on Purpose](https://salehsalem.medium.com/itqan-engineering-the-skill-that-breaks-your-code-on-purpose-68781e30fd3e)** · `construct`: test-first in your codebase's own style, then mutating the code to prove the test can actually fail.
6. **[The Skill That Reads the Log After the Test Passes](https://salehsalem.medium.com/itqan-engineering-the-skill-that-reads-the-log-after-the-test-passes-ac137c586508)** · `verify`: exercising the system rather than the assertions, reading the count not just the outcome, and treating an intermittent failure as the reproduction.
7. **[The Skill That Reviews Without Touching](https://salehsalem.medium.com/itqan-engineering-the-skill-that-reviews-without-touching-9c24480f2801)** · `inspect`: a five-axis review where every finding is proven, causes are reported instead of symptoms, and the reviewer never edits what it judges.
8. **[The Skill That Found a Critical and Stopped](https://salehsalem.medium.com/itqan-engineering-the-skill-that-found-a-critical-and-stopped-43e8f510f723)** · `harden`: proving the attack instead of describing it, triaging by reachability rather than scanner count, and waiting for a human yes before touching authentication.
9. **[The Skill That Said Merge Yes, Deploy No](https://salehsalem.medium.com/itqan-engineering-the-skill-that-said-merge-yes-deploy-no-beta-a077dc0d5ae0)** · `release`: a checklist where every item carries evidence, why "ready to merge" and "safe to deploy" are separate verdicts, and a rollback plan written before anything ships.

The series continues: how the suite is invoked and adapts, then one article per skill, each grounded in a real run.

---

## Repo layout

```
├── SKILL.md                 ← root router (whole-suite installs)
├── CONVENTIONS.md           ← shared backbone (§1–§20) every skill reads
├── skills/<name>/SKILL.md   ← the 12 skills
├── references/disciplines/  ← stack + concern knowledge packs
├── templates/               ← workspace bootstrap scripts (bash · PowerShell)
├── docs/                    ← 📘 the Book
├── install.sh               ← guided installer
└── .github/                 ← CI: 7 structure guards + executable command tests
```

MIT — see [LICENSE](LICENSE).
