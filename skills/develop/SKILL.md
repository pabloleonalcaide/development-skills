---
name: develop
description: Orchestrates any non-trivial development task end-to-end — discovery, alignment, blueprint, registration, implementation and delivery. Routes to a branch (feature/bugfix/refactor/deprecation) and reuses specialized skills (grilling, domain-modeling, tdd, diagnose, deprecation, security-hardening, api-design, observability, to-tickets, harden, create-pr); an analysis task is handed to analyze. Use when starting a feature, bugfix, refactor or deprecation, or when the user says "let's build this", "let's implement", or invokes /develop.
---

# develop

> **Local overlay:** if `~/.claude/skill-overlays/develop.md` exists, read it before
> starting. It holds your local conventions, applies to every file of this skill (blueprint,
> branches, explainer, reviewer) and wins over them where they conflict.

A thin **router** that gives every piece of work the same backbone — *align before coding* — while delegating the middle to the right specialized skill.

## Governing principle (read first)

**This skill owns the PROCESS. Each repo owns its CONVENTIONS in `.ai-context/`.**
Never hardcode repo-specific rules (test patterns, CI commands, architecture) here.
At every step that needs conventions, **read the repo's `.ai-context/`** (`testing.md`,
`architecture*.md`, `good_practices.md`, `styling.md`, and `CLAUDE.md`/`AGENTS.md`). If a needed
convention file is missing, **say so and ask** — never invent it.

> This framework is **opinionated**: it assumes **DDD + hexagonal architecture + strict TDD**.
> See [PHILOSOPHY.md](../../PHILOSOPHY.md). Framework- and project-specific detail (naming,
> layering, DI wiring) lives in the repo's `.ai-context/architecture.md`, not here.

## Step 0 — Detect the branch (infer + confirm)

Infer the work type from the request and the impact analysis, then **confirm in one line**
before proceeding ("I'll treat this as a *bugfix*, ok?").

| Branch | When | Execution core | Exit gate |
|--------|------|----------------|-----------|
| **feature** | new code / endpoint / use case | TDD loop (`tdd`) — RED first | tests + build + visual (if UI) → PR |
| **bugfix** | something broken / regression | `diagnose` → RED regression test | regression test green → PR |
| **refactor** | behavior-preserving change, incl. mechanical renames | existing tests as the contract | tests still green → PR |
| **deprecation** | remove / rename / migrate away from code, fields, endpoints, flags | `deprecation` (consumer search, expand/contract) | consumers proven at 0, or the expand/contract step declared → PR |
| **analysis** | audit / investigation, no code | **routes to `/analyze`** — no blueprint, no phases C–E | verified findings report → **no PR** |

**One primary branch per task.** If work of a different nature appears mid-flight, it is a
scope signal → see Checkpoints. Don't mix it in (separate branch/PR).

See `branches/<branch>.md` for each execution core. Read it when you enter that branch. Every
branch file has the same sections — **Loop · Proved by · Exit evidence · Notes** — and once its
exit evidence holds, the flow returns to phase E: hardening → gate → explainer → `/create-pr`.
An analysis is not a branch file: confirm in one line and invoke `/analyze`, which owns it end to end.

## The flow (phases A–E)

**Read [PHASES.md](PHASES.md) before phase A and [IMPLEMENTATION.md](IMPLEMENTATION.md) before
phase E.** What must never be lost:

- **A · Discovery** — always; depth scales with impact. Read the ticket before memory, then list
  the premises with their source, each marked verified or assumed.
- **B · Alignment** — infer + confirm in one line, then `/grilling` (+ `/domain-modeling` when the
  work introduces or redefines a business noun). Flag the hard decisions; settle new seams here.
- **C · Blueprint** — the **single human approval gate**. Plan mode; first three lines are the
  `kind: <branch>` front-matter, in English. Behaviour rules `B1…Bn` with `proved by:`, every
  quoted symbol verified, the [Impacts](BLUEPRINT.md#impacts) table filled.
  **Approval is the durable authorization** for tests, code, commits, push and the PR.
- **D · Registration** — after approval only: adopt or create the task, create the branch by
  hand, keep the blueprint out of the repo tree. Where the branch goes (main checkout or a
  worktree) follows the user's branching rule; when it says to ask, ask before EnterWorktree.
- **E · Implementation** — the branch's core (RED-first TDD for feature/bugfix, printed and
  continued; a fresh `test-author` writes the tests of `blind` rules), `/harden` with the
  Behaviour rules (never the Steps), the discovered CI gate, the PR explainer, `/create-pr`
  without asking, and a closing by exception.

## Checkpoints (hard stops, by trigger — not by phase)

D–E run autonomously **except** when one fires (detail in [CHECKPOINTS.md](CHECKPOINTS.md)):
1. visual impact → confirm in the browser before `/create-pr`; 2. out-of-scope work → stop if it
blocks, else note and continue; 3. genuine design gap, incl. behaviour that reaches no named
seam or a rule that reads two ways; 4. data impact → draft the downstream notice for your
approval; 5. RED for the wrong reason you can't fix in the test; 6. gate fails and the fix is
outside the blueprint.
Nothing else stops the flow.

## Delegation

Two kinds. **Cores** (`grilling`, `domain-modeling`, `analyze`) are model-invocable — the router confirms
in one line, then invokes them directly (they are *not* the user-only `grill-me`/`grill-with-docs`
wrappers). **Entry-points** (the rest) are direct user skills: the router **suggests** them; on
your explicit "yes" it runs the full skill (never a diluted inline version, never silently).

**Which "yes" covers what.** The branch's execution core (`tdd`, `diagnose`, `deprecation`),
`harden` and `create-pr` are **named in the blueprint** (Branch, Steps), so approving the blueprint *is* the
explicit yes for them — don't ask again in E. Inside `develop`, `diagnose`'s "show the
hypotheses" step prints them ranked and continues; it stops only when none survives
instrumentation (Checkpoint 3). Everything else (`prototype`, `to-tickets`, and the impact skills
before the blueprint exists) still needs its own one-line suggestion and your "yes".

| Skill | Phase | Default |
|-------|-------|---------|
| `grilling` (core) | B | almost always — the alignment interview |
| `domain-modeling` (core) | B | added to `grilling` when work touches the domain (introduces/redefines a business noun) |
| `prototype` | B | suggested for risky decisions (state machines, data models) |
| `to-tickets` | C | by signals (size, slices, deps) |
| `tdd` | E (feature/bugfix) | non-skippable |
| `diagnose` | E (bugfix) | always for bugs |
| `deprecation` | E (deprecation) | always for the deprecation branch |
| impact skills (`security-hardening`, `api-design`, `observability`) | B–C | when the blueprint's [Impacts](BLUEPRINT.md#impacts) table says *yes* |
| `harden` | E (hardening) | always |
| `create-pr` | E (delivery) | always |
| `analyze` (core) | Step 0 | the analysis branch — owns the task end to end |

## When NOT to use

- Trivial edits (a typo, a one-line config change) — just do them.
- Pure questions about the code — answer them; when a verified report is the deliverable, that is `/analyze`.
- Inside a subagent — the router runs in the main conversation, where the human gate lives.

## Common Rationalizations

| Rationalization | Reality |
|---|---|
| "The blueprint already covers this, I'll skip the checkpoint" | Checkpoints fire on triggers the blueprint could not foresee; the blueprint authorizes the plan, not surprises. |
| "It's small, no need to align" | Small tasks with an unstated assumption produce the biggest rewrites. Infer + confirm takes one line. |
| "I'll write the code and then the test" | Plan approval does not exempt TDD. RED first, always. |
| "Let me ask again before pushing" | The approved blueprint authorized commits, push and PR. Re-asking is noise; only a Checkpoint stops the flow. |
| "I'll pass `/harden` the whole blueprint, more context helps" | The steps describe the solution; a reviewer who knows the intended fix checks the intent, not the code. Behaviour rules only. |

## Red Flags

- A commit exists before the blueprint was approved, or on the main branch.
- A test reaches no seam named in the blueprint, or its expectation changed just to reach GREEN.
- A `B#` reaches hardening with an empty `proved by:`, or the blueprint quotes a symbol that
  doesn't exist.
- The closing repeats the blueprint, lists files, or hides a skipped/failed gate.
- Out-of-scope changes folded into the PR instead of noted.
- A PR without an explainer, or an explainer built before the diff was frozen.

## Verification

- [ ] Blueprint approved, branch created by hand, no commits on main
- [ ] Ticket premises listed and marked verified/assumed before the grilling
- [ ] RED observed for each behavior before its GREEN; every `B#` has `proved by:` filled
- [ ] `/harden` reported both axes (+ mechanical); findings fixed or justified
- [ ] Gate commands discovered and run; output green (or failure reported)
- [ ] PR explainer built and linked from (or embedded in) the PR; the closing says which
- [ ] Every checkpoint that fired was resolved; parked items listed under Pending

## Where things live (two homes)

- **Process** → this skills framework. One source of truth for *how we work*.
- **Conventions** → `<repo>/.ai-context/` (per repo). What's specific to each repo.
- **Ephemeral** (blueprint; `/analyze`'s report) → scratchpad, linked from the tracker. Never
  scattered `.md` in the repo tree.
- **For the reviewer** (PR explainer) → a page published by the harness and linked from the PR,
  or a `<details>` block in the PR body.
