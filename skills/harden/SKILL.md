---
name: harden
description: Harden a finished branch before its PR — freeze the diff, run two fresh read-only reviewers in parallel (Standards against the repo's conventions, Spec against the expected behaviour rules), a mechanical scan for anything that lowers the quality bar, and hexagonal dependency rules where they apply; then triage and fix. Use when the work on a branch is done and verified locally and you want an independent review before opening the PR, when the user says "harden this", "review my branch before the PR", or as phase E's hardening step of /develop. Not for reviewing someone else's open PR (that is receiving-code-review).
---

# harden

> **Local overlay:** if `~/.claude/skill-overlays/harden.md` exists, read it before starting. It
> holds your local conventions (extra Standards checks, repo-specific cheap checks) and wins over
> this file where they conflict.

Review the diff with eyes that did not write it, on two separate axes, so a clean pass on one
can't hide a failure on the other. **Standards**: does the code meet this repo's conventions?
**Spec**: does it do what was asked — all of it, and nothing more?

## Inputs

- **Base ref** (`/harden <base>`; default: the remote default branch).
- **Expected behaviour** for the Spec axis: the rules `B1…Bn` with their `proved by:`, the out-of-scope
  list and the task. `/develop` passes them from the blueprint. Run on its own, ask once for the
  expected outcomes (written as outcomes, not solutions); with none, run Standards only and say the
  Spec axis was skipped.

## When NOT to use

- Someone else's open PR, or review comments you received — that is `receiving-code-review`.
- Work still in progress: the diff must be frozen. Finish the branch first.
- Inside a subagent: the reviewers are themselves subagents and must be dispatched from the main
  conversation.

## Process

1. **Freeze the diff.** Commit everything; note `git diff <base>...HEAD` and the changed-file list.
   No code changes until every reviewer has reported.
2. **Dispatch both reviewers in parallel, in one message** — the named agents `standards-reviewer`
   and `spec-reviewer`, blind per [BLIND-DISPATCH.md](../develop/BLIND-DISPATCH.md). Build each
   prompt per [REVIEWER.md](REVIEWER.md), with [SMELL-BASELINE.md](SMELL-BASELINE.md) pasted in
   for Standards.
3. **Mechanical** — run [scripts/guard-bar.sh](scripts/guard-bar.sh) `<base>`: it lists added
   suppressions (`@ts-ignore`, `eslint-disable`, `biome-ignore`, coverage ignores), skipped or
   focused tests, loose assertions, stubs, deleted tests/assertions and quality-bar changes in
   config. Classify every hit: unjustified → fix; justified → keep and say why in the report.
   **Tightening the bar is silent; loosening it is loud.** Add any repo-specific cheap checks
   (e.g. raw literals in tests) per conventions or overlay.
4. **Architecture** — in a repo with `domain/`, `use-cases/`, `infrastructure/` layers, run
   `/validate-architecture --base <base>` in its non-interactive mode (dependency rules only).
5. **Triage, then fix** every finding per [REVIEWER.md § Triage](REVIEWER.md#triage-yours-before-fixing);
   CRITICAL and ERROR architecture findings count as *Real*.
6. **Report** under `## Standards`, `## Spec`, `## Mechanical` and `## Architecture`, without
   re-ranking across axes: each finding with its class and what was done.

## Common Rationalizations

| Rationalization | Reality |
|---|---|
| "A fork is faster, it already knows the code" | A fork inherits the author's context and reviews with the author's blind spots. Fresh named reviewers only. |
| "I'll give the Spec reviewer the whole plan, more context helps" | The steps describe the solution; a reviewer who knows the intended fix checks the intent, not the code. Behaviour rules only. |
| "One reviewer can cover both axes" | Merged, a clean Standards pass hides a Spec failure. Two prompts, two reports. |
| "This suppression is obviously fine" | Then say why in the report; an unexplained loosening of the bar is a finding. |

## Red Flags

- Code changed while the reviewers were reading (a moving diff).
- A reviewer prompt that holds the session's reasoning, the plan's steps or the intended fix.
- A finding dropped as *Speculative* that both reviewers raised at the same spot.
- A `guard-bar.sh` hit with no classification.

## Verification

- [ ] Both axes reported (or Spec marked skipped, with why), plus Mechanical and, where it applies, Architecture
- [ ] Every finding classified and either fixed or justified
- [ ] The diff the reviewers read is the diff that was fixed (no moving diff)
