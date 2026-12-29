# development-skills

An **opinionated** agent workflow for building software with **DDD + hexagonal architecture + strict TDD**, packaged as [Claude Code](https://www.anthropic.com/claude-code) skills.

At its center is `develop`: a thin **router** that gives every non-trivial task the same backbone — *align before you code* — and delegates the middle to focused skills.

> This is opinionated by design. Read [PHILOSOPHY.md](./PHILOSOPHY.md) before adopting it.

## The flow

`develop` routes each task through five phases and one of four branches. Step 0 picks the branch; phases A–D are common to every branch, and the branch decides what *Build* means inside phase E. An analysis task is handed to `analyze`, which ends in a verified report.

```mermaid
flowchart TD
    S0{"Step 0 · detect branch<br/>infer + confirm"}
    S0 --> A["A · Discovery<br/>map impact · list premises, verified or assumed"]
    A --> B["B · Alignment<br/>/grilling (+ /domain-modeling if it touches the domain)"]
    B --> C{"C · Blueprint<br/>⏸ the single human approval gate<br/>behaviour rules B1…Bn · seams under test · impacts"}
    C -->|approved| D["D · Registration<br/>tracker task + branch by hand"]
    D --> E1["E.1 · Build — the branch's core<br/>feature: tdd, RED first (risky rules: blind test-author) · bugfix: diagnose → regression test<br/>refactor: existing tests · deprecation: consumers at 0 / expand-contract"]
    E1 --> E2["E.2 · /harden a frozen diff<br/>standards-reviewer ∥ spec-reviewer · guard-bar.sh · validate-architecture"]
    E2 --> E3["E.3 · CI gate, discovered from the repo"]
    E3 --> E4["E.4 · PR explainer"]
    E4 --> PR(["E.5 · /create-pr"])
    S0 -->|analysis| AN["/analyze<br/>findings with evidence · blind adversarial verification"]
    AN --> REP(["Report — no PR"])
```

| Branch | When | Execution core | Exit |
|--------|------|----------------|------|
| feature | new code / use case | `tdd` — RED first | tests + build → PR |
| bugfix | something broken | `diagnose` → RED regression test, written blind to the fix | regression green → PR |
| refactor | behavior-preserving | existing tests as contract | tests still green → PR |
| deprecation | remove / rename / migrate away | `deprecation` — consumer search, expand/contract | consumers at 0 or step declared → PR |
| analysis | audit, no code | handed to `analyze`: discovery + blind adversarial verification | verified report — no PR |

The router is `skills/develop/SKILL.md`; phases A–D live in `PHASES.md`, phase E in `IMPLEMENTATION.md`, the hard stops in `CHECKPOINTS.md` and each branch's core in `branches/<branch>.md` (all with the same sections: Loop · Proved by · Exit evidence · Notes). Every hand-off to a fresh agent follows `BLIND-DISPATCH.md`.

### What you decide, and what runs on its own

You confirm the branch and the alignment grilling in one line each, then **approve the blueprint**. That approval is the authorization for the whole task: writing tests and code, committing, pushing and opening the PR happen without asking again. Only a **checkpoint** stops the flow, and each one has a trigger:

1. Visual impact declared: you confirm the render in the browser before the PR.
2. Out-of-scope work appears: it stops if it blocks; otherwise it is noted and reported at the end, never folded into the PR.
3. A genuine design gap, including behaviour that no seam in the blueprint can reach and rules that read two ways.
4. Data impact: a notice for the downstream data consumers is drafted for your approval.
5. A test goes RED for the wrong reason and the test itself can't be fixed.
6. The CI gate fails and the fix is outside the blueprint.

The closing reports by exception: the PR, the explainer, and only deviations, risks and pending work.

### The blueprint states behaviour, not just steps

Besides steps and files, the blueprint lists **behaviour rules** `B1…Bn`: observable outcomes, each with a `proved by:` slot that Build fills with the test that proves it (or marks as manual, with a reason). Every symbol, path and import the blueprint quotes is checked against the current code before you see it, and a contract change lists its whole ripple.

**Impacts drive the specialist skills.** The blueprint's Impacts table is the single registry of impacts (yes/no each; a new kind of impact is one more row): visual and data arm checkpoints; security, API contract and observability each run their skill (`security-hardening`, `api-design`, `observability`) before the blueprint is final, and its verification checklist feeds the *Standards* reviewer.

**Risky rules get an independent test.** The session that plans a feature also writes its tests, so a misread rule can end up in both the test and the code. Rules that touch security or data, or that are easy to misread, are marked `blind` in the blueprint: the `test-author` agent writes their tests from the rule and the public seam, without seeing the plan. A bugfix's regression test always works this way. In every branch, a test's expectations are frozen once it has been seen RED.

### Hardening

`harden` freezes the diff and reviews it along separate axes, reported apart so a clean one can't hide a failing one. `develop` runs it in phase E; you can also run `/harden` on any branch before its PR:

- **Standards**: the read-only `standards-reviewer` agent judges the diff against the repo's `.ai-context/`, the smell baseline and your review docs (`setup-review-docs`).
- **Spec**: the read-only `spec-reviewer` agent gets the behaviour rules and the task, **never the plan or the session's reasoning**, and checks that every rule is implemented and proved, that nothing unrequested was built and, for a bugfix, that the fix doesn't mask the symptom.
- **Mechanical**: `harden/scripts/guard-bar.sh` lists anything in the diff that lowers the quality bar (suppressions, skipped or deleted tests, loose assertions, weakened config).
- **Architecture**: in repos with `domain/`, `use-cases/` and `infrastructure/` layers, `validate-architecture` runs its dependency rules.

Every finding is triaged as **Real**, **Already handled**, **Speculative** or **Unrequested** before anything is fixed.

**Every PR carries an explainer** for a reviewer with no context: the problem, the chosen solution and the alternatives discarded, before/after screenshots or a diagram when there is something to see, and how to verify it (`create-pr/EXPLAINER.md`). It is a page linked from the PR when the harness can publish one (e.g. Claude Code Artifacts), and a `<details>` block in the PR body otherwise.

## Skills

| Skill | Role |
|-------|------|
| `develop` | the router — owns the process, delegates the middle |
| `grilling` | the alignment interview (model-invocable core) |
| `domain-modeling` | glossary + decisions into `.ai-context/` (model-invocable core) |
| `grill-me` / `grill-with-docs` | user-only entry points that run the cores |
| `to-spec` | turn context into a spec, publish to the tracker |
| `to-tickets` | break a plan into independently-grabbable tracer-bullet tickets |
| `tdd` | red-green-refactor loop |
| `diagnose` | disciplined reproduce → root-cause → regression-test loop |
| `analyze` | verified findings report for an audit or investigation — evidence per claim, blind verification, no PR |
| `harden` | pre-PR review of a frozen diff: Standards ∥ Spec reviewers, `guard-bar.sh`, architecture rules, triage |
| `security-hardening` | threat model + controls at design time (triggered by security impact) |
| `api-design` | stable contracts, add-not-modify, idempotency keys (triggered by API impact) |
| `observability` | logs/metrics/traces/alerts for the on-call's questions (triggered by observability impact) |
| `deprecation` | consumer search, expand/contract, safe removal (deprecation branch core) |
| `validate-architecture` | hexagonal layer-dependency and bounded-context checks; `harden` runs its dependency rules in hexagonal repos |
| `receiving-code-review` | verify review feedback before implementing it; push back with evidence |
| `review-pr` | review a teammate's PR: claims ledger against description and ticket, test gaps, `/code-review` bugs, draft comments posted only on approval |
| `prototype` | throwaway prototype to answer a design question |
| `create-pr` | commit, push, open the PR (generic) |
| `setup` | scaffold a repo's tracker / labels / domain-doc config |
| `setup-review-docs` | mine merged PRs into personal, unversioned review docs in `~/.claude/review-docs/<owner>/<repo>/` (known non-issues, pre-PR checks, footguns) read by builder and reviewers — nothing is written in the repo |
| `handoff` | compact the session for another agent, including what was approved |
| `write-a-skill` | author skills with the house anatomy (rationalizations, red flags, verification) |
| `disk-cleanup` | reclaim disk safely: stale worktrees (squash-merge aware), Docker test leftovers, regenerable caches |
| `clean-worktrees` | remove only clean, merged worktrees and their branches (narrower wrapper over `disk-cleanup`'s script) |
| `session-retro` | turn recent session transcripts into evidence-backed rule proposals and learning points, saved as a pending note |
| `retro` | debate a pending retro with the user one item at a time; apply only the approved diffs |

**The learning loop.** `session-retro` reads recent session transcripts for friction and proposes rules, each typed by how it will act: a **sensor** (a lint, test or hook that fails on the mistake; preferred), a **discoverability** fix (the rule existed but wasn't found, so make it findable instead of restating it) or a **guide** (written guidance, when nothing can check it). `/retro` then goes through the proposals with you one at a time and applies only what you approve; a sensor goes in only after it is shown to pass on the current code and fail on the mistake.

**Cores vs wrappers:** `grilling` and `domain-modeling` are model-invocable — `develop` and the model call them directly. `grill-me` / `grill-with-docs` are user-only entry points (`disable-model-invocation`); you invoke them with `/grill-me`, the model doesn't.

## Install

```bash
./install.sh          # symlinks skills/, agents/ and hooks/ into ~/.claude/{skills,agents,hooks}/
```

Or copy `skills/*` into your Claude Code skills directory. Then run `/setup` once per repo to configure its issue tracker (GitHub by default) and labels.

## Hooks (opt-in)

`install.sh` links the hooks into `~/.claude/hooks/` but never enables them. Enable one by adding it to `~/.claude/settings.json`.

- **`git-guardrails.pl`** (`PreToolUse` on `Bash`) denies `git add -A`/`--all`, force pushes (`--force`, `-f`, `+ref`; `--force-with-lease` is allowed), skipping hooks (`--no-verify`, `commit -n`), turning signing off, and what discards uncommitted work (`reset --hard`, `checkout .`, `restore .`, `clean -f`, `stash drop`/`clear`; naming the files is allowed). It asks before `gh pr merge`. Heredocs, quoted strings and comments are ignored, so a commit message that mentions a flag is not blocked. The denial tells the agent what to do instead, or to ask you to run it with `!`. It catches slips, not someone set on getting round it. Tests: `bash hooks/test-git-guardrails.sh`.

```json
{
  "hooks": {
    "PreToolUse": [
      { "matcher": "Bash", "hooks": [ { "type": "command", "command": "perl ~/.claude/hooks/git-guardrails.pl" } ] }
    ]
  }
}
```

## Checking this repo

```bash
scripts/check.sh      # also runs in CI on every PR (Ubuntu and macOS's bash 3.2)
```

It fails on a skill or agent whose `name` doesn't match its folder or file, a `description` over
1024 characters, a broken relative link, a malformed trigger eval, a shell script that doesn't
parse, or a failing bundled test (`git-guardrails`, `create-pr`'s staged scan). A `SKILL.md`
over 150 lines is a warning: move the detail into a sibling file.

**Trigger evals.** `skills/<skill>/evals/triggers.json` (today `develop`, `diagnose`, `tdd`) lists
requests that should and should not fire the skill, near-misses from its siblings included, as
`{"query", "should_trigger"}`. `check.sh` validates their shape only; run them with
`skill-creator`'s description-optimisation loop when you change a description.

## Conventions live in your repo, not here

Everything project-specific — test commands, architecture naming, CI, PR rules, the domain glossary, how work gets registered (`work-registration.md`: tracker, prefixes, branch naming) and who consumes your persisted data — lives in your repo's `.ai-context/`. The skills **read** it; they hardcode nothing.

Start from [`foundation/`](./foundation/) — a **loaded, opinionated baseline** of DDD/hexagonal/TDD doctrine (core) plus a catalogue of patterns. Copy it into a repo as `.ai-context/` and **extend** it; it is a base to grow, not empty templates. See [`foundation/README.md`](./foundation/README.md).

## Local overlays — personal conventions without forking a skill

Some conventions are yours rather than a repo's: the tracker you file tickets in, where your notes live, the language you write in, team rules you don't want in the shared repo. Keep the skills symlinked from here and put those rules in `~/.claude/skill-overlays/<skill>.md`. Skills that support it (`develop`, `harden`, `create-pr`, `api-design`, `deprecation`, `observability`, `security-hardening`, `to-tickets`, `receiving-code-review`, `review-pr`, `session-retro`, `retro`) read that file before starting, and it wins where it conflicts with the skill. An overlay is plain markdown, isn't versioned here, and holds only the differences.

## Credit

Derived from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT). `receiving-code-review` and the debugging references in `diagnose` are adapted from [obra/superpowers](https://github.com/obra/superpowers) (MIT). The process-skill anatomy, `security-hardening`, `api-design`, `observability`, `deprecation` and several techniques in `develop`/`grilling` draw on [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) (MIT). The traceable behaviour rules, the outcome-only reviewer prompts and triage, `setup-review-docs`, the guide/sensor split in `session-retro`, `create-pr`'s staged scan and partial staging, and `git-guardrails` are adapted from [artberri/skills](https://github.com/artberri/skills) (MIT). See [LICENSE](./LICENSE) and [PHILOSOPHY.md](./PHILOSOPHY.md#credit).
