# development-skills

An **opinionated** agent workflow for building software with **DDD + hexagonal architecture + strict TDD**, packaged as [Claude Code](https://www.anthropic.com/claude-code) skills.

At its center is `develop`: a thin **router** that gives every non-trivial task the same backbone — *align before you code* — and delegates the middle to focused skills.

> This is opinionated by design. Read [PHILOSOPHY.md](./PHILOSOPHY.md) before adopting it.

## The flow

`develop` routes each task through five phases and one of five branches. Phases A–D are common; the branch (detected in Step 0) governs the execution core in phase E and the exit.

```mermaid
flowchart TD
    S0{"Step 0 · detect branch<br/>infer + confirm"}
    S0 --> A["A · Discovery<br/>map impact — Plan / Explore"]
    A --> B["B · Alignment<br/>/grilling (+ /domain-modeling if it touches the domain)"]
    B --> C{"C · Blueprint<br/>⏸ single human approval gate<br/>seams under test · impacts: visual · data · security · API · observability"}
    C -->|approved| D["D · Registration<br/>tracker task + branch"]
    D --> E["E · Implementation<br/>build through named seams · harden (Standards ∥ Spec + guard-bar) · verify · explain · deliver"]
    E --> K{"execution core<br/>by branch"}
    K -->|feature| F["tdd — RED first"]
    K -->|bugfix| G["diagnose → regression test"]
    K -->|refactor| H["existing tests as contract"]
    K -->|deprecation| J["deprecation — consumers at 0 / expand-contract"]
    K -->|analysis| I["verified report"]
    F --> PR([Pull Request])
    G --> PR
    H --> PR
    J --> PR
    I --> REP([Report — no PR])
```

| Branch | When | Execution core | Exit |
|--------|------|----------------|------|
| feature | new code / use case | `tdd` — RED first | tests + build → PR |
| bugfix | something broken | `diagnose` → RED regression test, written blind to the fix | regression green → PR |
| refactor | behavior-preserving | existing tests as contract | tests still green → PR |
| deprecation | remove / rename / migrate away | `deprecation` — consumer search, expand/contract | consumers at 0 or step declared → PR |
| analysis | audit, no code | discovery + blind adversarial verification | verified report — no PR |

**Impacts drive the specialist skills.** The blueprint declares five impacts (yes/no): visual and data arm checkpoints; security, API contract and observability each run their skill (`security-hardening`, `api-design`, `observability`) before the blueprint is final, and its verification checklist feeds the *Standards* reviewer. The *Mechanical* hardening axis is a script, `develop/scripts/guard-bar.sh`, that lists anything in the diff lowering the quality bar (suppressions, skipped or deleted tests, loose assertions, weakened config).

**Every PR carries an explainer** for a reviewer with no context: the problem, the chosen solution and the alternatives discarded, before/after screenshots or a diagram when there is something to see, and how to verify it (`develop/PR-EXPLAINER.md`). It is a page linked from the PR when the harness can publish one (e.g. Claude Code Artifacts), and a `<details>` block in the PR body otherwise.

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
| `security-hardening` | threat model + controls at design time (triggered by security impact) |
| `api-design` | stable contracts, add-not-modify, idempotency keys (triggered by API impact) |
| `observability` | logs/metrics/traces/alerts for the on-call's questions (triggered by observability impact) |
| `deprecation` | consumer search, expand/contract, safe removal (deprecation branch core) |
| `validate-architecture` | hexagonal layer-dependency and bounded-context checks; `develop`'s hardening runs its dependency rules in hexagonal repos |
| `receiving-code-review` | verify review feedback before implementing it; push back with evidence |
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

**Reviewer agents:** `agents/standards-reviewer.md` and `agents/spec-reviewer.md` are the read-only reviewers `develop` dispatches in its hardening. The *Spec* reviewer gets the blueprint's behaviour rules (`B1…Bn`, each with the test that proves it) — outcomes, never the plan — and flags unproved rules and unrequested code.

**Cores vs wrappers:** `grilling` and `domain-modeling` are model-invocable — `develop` and the model call them directly. `grill-me` / `grill-with-docs` are user-only entry points (`disable-model-invocation`); you invoke them with `/grill-me`, the model doesn't.

## Install

```bash
./install.sh          # symlinks skills/, agents/ and hooks/ into ~/.claude/{skills,agents,hooks}/
```

Or copy `skills/*` into your Claude Code skills directory. Then run `/setup` once per repo to configure its issue tracker (GitHub by default) and labels.

## Hooks (opt-in)

`install.sh` links the hooks into `~/.claude/hooks/` but never enables them. Enable one by adding it to `~/.claude/settings.json`.

- **`git-guardrails.pl`** (`PreToolUse` on `Bash`) denies `git add -A`/`--all`, force pushes (`--force`, `-f`, `+ref`; `--force-with-lease` is allowed), skipping hooks (`--no-verify`, `commit -n`) and turning signing off. Heredocs, quoted strings and comments are ignored, so a commit message that mentions a flag is not blocked. The denial tells the agent what to do instead, or to ask you to run it with `!`. It catches slips, not someone set on getting round it. Tests: `bash hooks/test-git-guardrails.sh`.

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

Some conventions are yours rather than a repo's: the tracker you file tickets in, where your notes live, the language you write in, team rules you don't want in the shared repo. Keep the skills symlinked from here and put those rules in `~/.claude/skill-overlays/<skill>.md`. Skills that support it (`develop`, `create-pr`, `api-design`, `deprecation`, `observability`, `security-hardening`, `to-tickets`, `receiving-code-review`, `session-retro`, `retro`) read that file before starting, and it wins where it conflicts with the skill. An overlay is plain markdown, isn't versioned here, and holds only the differences.

## Credit

Derived from [mattpocock/skills](https://github.com/mattpocock/skills) (MIT). `receiving-code-review` and the debugging references in `diagnose` are adapted from [obra/superpowers](https://github.com/obra/superpowers) (MIT). The process-skill anatomy, `security-hardening`, `api-design`, `observability`, `deprecation` and several techniques in `develop`/`grilling` draw on [addyosmani/agent-skills](https://github.com/addyosmani/agent-skills) (MIT). The traceable behaviour rules, the outcome-only reviewer prompts and triage, `setup-review-docs`, the guide/sensor split in `session-retro`, `create-pr`'s staged scan and partial staging, and `git-guardrails` are adapted from [artberri/skills](https://github.com/artberri/skills) (MIT). See [LICENSE](./LICENSE) and [PHILOSOPHY.md](./PHILOSOPHY.md#credit).
